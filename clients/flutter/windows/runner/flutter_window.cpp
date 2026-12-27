
#include "flutter_window.h"

#include <dwmapi.h>
#include <windowsx.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <optional>
#include <string>
#include <utility>
#include <variant>

#include "flutter/generated_plugin_registrant.h"

namespace {

constexpr UINT_PTR kWindowAnimationTimerId = 1001;
constexpr UINT kWindowAnimationIntervalMs = 16;
constexpr ULONGLONG kWindowAnimationDurationMs = 280;

constexpr int kPanelLogicalMinWidth = 360;
constexpr int kPanelLogicalMinHeight = 420;
constexpr int kResizeBorderLogical = 8;

constexpr int kDefaultPanelLogicalWidth = 440;
constexpr int kDefaultPanelLogicalHeight = 640;

constexpr int kOrbLogicalWidth = 144;
constexpr int kOrbLogicalHeight = 144;

constexpr wchar_t kChildWindowOwnerProperty[] =
    L"NezFlutterWindowOwner";

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  MARGINS margins = {-1, -1, -1, -1};
  DwmExtendFrameIntoClientArea(GetHandle(), &margins);

  RECT frame = GetClientArea();

  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left,
      frame.bottom - frame.top,
      project_);

  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }

  RegisterPlugins(flutter_controller_->engine());

  backend_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "nez/backend_process",
          &flutter::StandardMethodCodec::GetInstance());

  backend_channel_->SetMethodCallHandler(
      [this](const auto& call, auto result) {
        HandleBackendMethodCall(call, std::move(result));
      });

  window_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "nez/window",
          &flutter::StandardMethodCodec::GetInstance());

  window_channel_->SetMethodCallHandler(
      [this](const auto& call, auto result) {
        HandleWindowMethodCall(call, std::move(result));
      });

  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  if (!InstallChildWindowSubclass()) {
    return false;
  }

  flutter_controller_->engine()->SetNextFrameCallback([this]() {
    this->Show();
  });

  flutter_controller_->ForceRedraw();

  return true;
}

bool FlutterWindow::InstallChildWindowSubclass() {
  if (!flutter_controller_ || !flutter_controller_->view()) {
    return false;
  }

  HWND child = flutter_controller_->view()->GetNativeWindow();

  if (child == nullptr) {
    return false;
  }

  if (!SetPropW(
          child,
          kChildWindowOwnerProperty,
          reinterpret_cast<HANDLE>(this))) {
    return false;
  }

  SetLastError(0);

  const LONG_PTR previous_proc = SetWindowLongPtrW(
      child,
      GWLP_WNDPROC,
      reinterpret_cast<LONG_PTR>(&FlutterWindow::ChildWindowProc));

  if (previous_proc == 0 && GetLastError() != 0) {
    RemovePropW(child, kChildWindowOwnerProperty);
    return false;
  }

  child_window_ = child;
  child_original_proc_ = reinterpret_cast<WNDPROC>(previous_proc);

  return child_original_proc_ != nullptr;
}

void FlutterWindow::RemoveChildWindowSubclass() {
  if (child_window_ != nullptr) {
    if (child_original_proc_ != nullptr &&
        IsWindow(child_window_)) {
      SetWindowLongPtrW(
          child_window_,
          GWLP_WNDPROC,
          reinterpret_cast<LONG_PTR>(child_original_proc_));
    }

    RemovePropW(child_window_, kChildWindowOwnerProperty);
  }

  child_window_ = nullptr;
  child_original_proc_ = nullptr;
}

LRESULT CALLBACK FlutterWindow::ChildWindowProc(
    HWND window,
    UINT message,
    WPARAM wparam,
    LPARAM lparam) {
  auto* owner = reinterpret_cast<FlutterWindow*>(
      GetPropW(window, kChildWindowOwnerProperty));

  if (owner != nullptr &&
      message == WM_NCHITTEST &&
      owner->panel_mode_ &&
      !owner->window_animation_active_) {
    HWND parent = owner->GetHandle();

    RECT bounds{};

    if (parent != nullptr &&
        GetWindowRect(parent, &bounds)) {
      const UINT dpi = GetDpiForWindow(parent);

      const int border = std::max(
          6,
          MulDiv(
              kResizeBorderLogical,
              dpi == 0 ? USER_DEFAULT_SCREEN_DPI : dpi,
              USER_DEFAULT_SCREEN_DPI));

      const int x = GET_X_LPARAM(lparam);
      const int y = GET_Y_LPARAM(lparam);

      const bool near_left = x < bounds.left + border;
      const bool near_right = x >= bounds.right - border;
      const bool near_top = y < bounds.top + border;
      const bool near_bottom = y >= bounds.bottom - border;

      if (near_left || near_right || near_top || near_bottom) {
        // Let the parent window perform native resize hit-testing.
        return HTTRANSPARENT;
      }
    }
  }

  if (owner != nullptr && owner->child_original_proc_ != nullptr) {
    return CallWindowProcW(
        owner->child_original_proc_,
        window,
        message,
        wparam,
        lparam);
  }

  return DefWindowProcW(window, message, wparam, lparam);
}

void FlutterWindow::HandleBackendMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (call.method_name() == "createJob") {
    if (backend_job_ != nullptr) {
      result->Success();
      return;
    }

    backend_job_ = CreateJobObjectW(nullptr, nullptr);

    if (backend_job_ == nullptr) {
      result->Error(
          "JOB_CREATE_FAILED",
          "Windows could not create the backend Job Object.");
      return;
    }

    JOBOBJECT_EXTENDED_LIMIT_INFORMATION limits{};

    limits.BasicLimitInformation.LimitFlags =
        JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;

    if (!SetInformationJobObject(
            backend_job_,
            JobObjectExtendedLimitInformation,
            &limits,
            sizeof(limits))) {
      CloseHandle(backend_job_);
      backend_job_ = nullptr;

      result->Error(
          "JOB_CONFIGURE_FAILED",
          "Windows could not configure the backend Job Object.");
      return;
    }

    result->Success();
    return;
  }

  if (call.method_name() == "assignProcess") {
    if (backend_job_ == nullptr) {
      result->Error(
          "JOB_NOT_CREATED",
          "The backend Job Object has not been created.");
      return;
    }

    const auto* arguments = call.arguments();

    if (arguments == nullptr) {
      result->Error("INVALID_PID", "A process ID is required.");
      return;
    }

    int64_t process_id = 0;

    if (const auto* int32_value =
            std::get_if<int32_t>(arguments)) {
      process_id = *int32_value;
    } else if (const auto* int64_value =
                   std::get_if<int64_t>(arguments)) {
      process_id = *int64_value;
    } else {
      result->Error(
          "INVALID_PID",
          "The process ID must be an integer.");
      return;
    }

    if (process_id <= 0 ||
        process_id > static_cast<int64_t>(MAXDWORD)) {
      result->Error(
          "INVALID_PID",
          "The process ID is outside the valid range.");
      return;
    }

    HANDLE process = OpenProcess(
        PROCESS_SET_QUOTA | PROCESS_TERMINATE,
        FALSE,
        static_cast<DWORD>(process_id));

    if (process == nullptr) {
      result->Error(
          "PROCESS_OPEN_FAILED",
          "Windows could not open the backend process.");
      return;
    }

    const BOOL assigned =
        AssignProcessToJobObject(backend_job_, process);

    CloseHandle(process);

    if (!assigned) {
      result->Error(
          "PROCESS_ASSIGN_FAILED",
          "Windows could not assign the backend to its Job Object.");
      return;
    }

    result->Success(flutter::EncodableValue(true));
    return;
  }

  if (call.method_name() == "closeJob") {
    if (backend_job_ != nullptr) {
      CloseHandle(backend_job_);
      backend_job_ = nullptr;
    }

    result->Success();
    return;
  }

  result->NotImplemented();
}

void FlutterWindow::HandleWindowMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (call.method_name() == "setMode") {
    const auto* arguments = call.arguments();

    if (arguments == nullptr) {
      result->Error("INVALID_MODE", "A window mode is required.");
      return;
    }

    const auto* mode = std::get_if<std::string>(arguments);

    if (mode == nullptr ||
        (*mode != "orb" && *mode != "panel")) {
      result->Error(
          "INVALID_MODE",
          "The window mode must be 'orb' or 'panel'.");
      return;
    }

    if (!SetWindowMode(*mode)) {
      result->Error(
          "WINDOW_RESIZE_FAILED",
          "Windows could not resize the Nez window.");
      return;
    }

    result->Success();
    return;
  }

  if (call.method_name() == "startDragging") {
    HWND window = GetHandle();

    if (window == nullptr) {
      result->Error(
          "WINDOW_UNAVAILABLE",
          "The Nez window is unavailable.");
      return;
    }

    ReleaseCapture();
    SendMessage(window, WM_NCLBUTTONDOWN, HTCAPTION, 0);

    result->Success();
    return;
  }

  if (call.method_name() == "quit") {
    HWND window = GetHandle();

    if (window != nullptr) {
      PostMessage(window, WM_CLOSE, 0, 0);
    }

    result->Success();
    return;
  }

  result->NotImplemented();
}

bool FlutterWindow::SetWindowMode(const std::string& mode) {
  HWND window = GetHandle();

  if (window == nullptr || !flutter_controller_) {
    return false;
  }

  RECT bounds{};

  if (!GetWindowRect(window, &bounds)) {
    return false;
  }

  const bool requesting_panel = mode == "panel";
  const bool was_panel = panel_mode_;

  const UINT dpi = GetDpiForWindow(window);
  const UINT effective_dpi =
      dpi == 0 ? USER_DEFAULT_SCREEN_DPI : dpi;

  // Save the panel's intended size before switching back to orb mode.
  // If an animation is active, use its destination rather than its
  // intermediate dimensions.
  if (was_panel && !requesting_panel) {
    int physical_width = bounds.right - bounds.left;
    int physical_height = bounds.bottom - bounds.top;

    if (window_animation_active_) {
      physical_width = animation_target_width_;
      physical_height = animation_target_height_;
    }

    last_panel_width_ = MulDiv(
        physical_width,
        USER_DEFAULT_SCREEN_DPI,
        effective_dpi);

    last_panel_height_ = MulDiv(
        physical_height,
        USER_DEFAULT_SCREEN_DPI,
        effective_dpi);

    has_saved_panel_size_ =
        last_panel_width_ > 0 && last_panel_height_ > 0;
  }

  int logical_width = kOrbLogicalWidth;
  int logical_height = kOrbLogicalHeight;

  if (requesting_panel) {
    if (has_saved_panel_size_) {
      logical_width = last_panel_width_;
      logical_height = last_panel_height_;
    } else {
      logical_width = kDefaultPanelLogicalWidth;
      logical_height = kDefaultPanelLogicalHeight;
    }
  }

  int target_width = MulDiv(
      logical_width,
      effective_dpi,
      USER_DEFAULT_SCREEN_DPI);

  int target_height = MulDiv(
      logical_height,
      effective_dpi,
      USER_DEFAULT_SCREEN_DPI);

  if (requesting_panel) {
    HMONITOR monitor = MonitorFromWindow(
        window,
        MONITOR_DEFAULTTONEAREST);

    MONITORINFO monitor_info{};
    monitor_info.cbSize = sizeof(monitor_info);

    if (monitor != nullptr &&
        GetMonitorInfoW(monitor, &monitor_info)) {
      const int work_width =
          monitor_info.rcWork.right - monitor_info.rcWork.left;

      const int work_height =
          monitor_info.rcWork.bottom - monitor_info.rcWork.top;

      target_width = std::min(target_width, work_width);
      target_height = std::min(target_height, work_height);
    }
  }

  panel_mode_ = requesting_panel;

  const int current_width = bounds.right - bounds.left;
  const int current_height = bounds.bottom - bounds.top;

  KillTimer(window, kWindowAnimationTimerId);
  window_animation_active_ = false;

  if (current_width == target_width &&
      current_height == target_height) {
    flutter_controller_->ForceRedraw();
    return true;
  }

  animation_start_width_ = current_width;
  animation_start_height_ = current_height;

  animation_target_width_ = target_width;
  animation_target_height_ = target_height;

  window_animation_start_ = GetTickCount64();
  window_animation_active_ = true;

  if (SetTimer(
          window,
          kWindowAnimationTimerId,
          kWindowAnimationIntervalMs,
          nullptr) == 0) {
    window_animation_active_ = false;

    if (!SetWindowPos(
            window,
            nullptr,
            bounds.left,
            bounds.top,
            target_width,
            target_height,
            SWP_NOZORDER | SWP_NOACTIVATE)) {
      return false;
    }

    flutter_controller_->ForceRedraw();
  }

  return true;
}

void FlutterWindow::AnimateWindowStep() {
  HWND window = GetHandle();

  if (window == nullptr || !window_animation_active_) {
    return;
  }

  RECT bounds{};

  if (!GetWindowRect(window, &bounds)) {
    KillTimer(window, kWindowAnimationTimerId);
    window_animation_active_ = false;
    return;
  }

  const ULONGLONG elapsed =
      GetTickCount64() - window_animation_start_;

  const double progress = std::min(
      1.0,
      static_cast<double>(elapsed) /
          static_cast<double>(kWindowAnimationDurationMs));

  const double inverse = 1.0 - progress;
  const double eased_progress = 1.0 - inverse * inverse * inverse;

  const int width = static_cast<int>(std::round(
      animation_start_width_ +
      (animation_target_width_ - animation_start_width_) *
          eased_progress));

  const int height = static_cast<int>(std::round(
      animation_start_height_ +
      (animation_target_height_ - animation_start_height_) *
          eased_progress));

  const bool completed = progress >= 1.0;

  const int final_width =
      completed ? animation_target_width_ : width;

  const int final_height =
      completed ? animation_target_height_ : height;

  if (!SetWindowPos(
          window,
          nullptr,
          bounds.left,
          bounds.top,
          final_width,
          final_height,
          SWP_NOZORDER | SWP_NOACTIVATE)) {
    KillTimer(window, kWindowAnimationTimerId);
    window_animation_active_ = false;
    return;
  }

  if (completed) {
    KillTimer(window, kWindowAnimationTimerId);
    window_animation_active_ = false;

    flutter_controller_->ForceRedraw();

    RedrawWindow(
        window,
        nullptr,
        nullptr,
        RDW_INVALIDATE | RDW_ALLCHILDREN);
  }
}

void FlutterWindow::OnDestroy() {
  HWND window = GetHandle();

  if (window != nullptr) {
    KillTimer(window, kWindowAnimationTimerId);
  }

  window_animation_active_ = false;
  panel_mode_ = false;

  RemoveChildWindowSubclass();

  backend_channel_.reset();
  window_channel_.reset();

  flutter_controller_.reset();

  if (backend_job_ != nullptr) {
    CloseHandle(backend_job_);
    backend_job_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT FlutterWindow::MessageHandler(
    HWND hwnd,
    UINT const message,
    WPARAM const wparam,
    LPARAM const lparam) noexcept {
  if (message == WM_TIMER &&
      wparam == kWindowAnimationTimerId) {
    AnimateWindowStep();
    return 0;
  }

  if (message == WM_GETMINMAXINFO && panel_mode_) {
    auto* limits = reinterpret_cast<MINMAXINFO*>(lparam);

    if (limits != nullptr) {
      HMONITOR monitor = MonitorFromWindow(
          hwnd,
          MONITOR_DEFAULTTONEAREST);

      MONITORINFO monitor_info{};
      monitor_info.cbSize = sizeof(monitor_info);

      if (monitor != nullptr &&
          GetMonitorInfoW(monitor, &monitor_info)) {
        const int work_width =
            monitor_info.rcWork.right - monitor_info.rcWork.left;

        const int work_height =
            monitor_info.rcWork.bottom - monitor_info.rcWork.top;

        const UINT dpi = GetDpiForWindow(hwnd);
        const UINT effective_dpi =
            dpi == 0 ? USER_DEFAULT_SCREEN_DPI : dpi;

        const int requested_min_width = MulDiv(
            kPanelLogicalMinWidth,
            effective_dpi,
            USER_DEFAULT_SCREEN_DPI);

        const int requested_min_height = MulDiv(
            kPanelLogicalMinHeight,
            effective_dpi,
            USER_DEFAULT_SCREEN_DPI);

        limits->ptMinTrackSize.x =
            std::min(requested_min_width, work_width);

        limits->ptMinTrackSize.y =
            std::min(requested_min_height, work_height);

        limits->ptMaxTrackSize.x = work_width;
        limits->ptMaxTrackSize.y = work_height;
      }
    }

    return 0;
  }

  if (message == WM_NCHITTEST &&
      panel_mode_ &&
      !window_animation_active_) {
    RECT bounds{};

    if (GetWindowRect(hwnd, &bounds)) {
      const UINT dpi = GetDpiForWindow(hwnd);

      const int border = std::max(
          6,
          MulDiv(
              kResizeBorderLogical,
              dpi == 0 ? USER_DEFAULT_SCREEN_DPI : dpi,
              USER_DEFAULT_SCREEN_DPI));

      const int x = GET_X_LPARAM(lparam);
      const int y = GET_Y_LPARAM(lparam);

      const bool near_left = x < bounds.left + border;
      const bool near_right = x >= bounds.right - border;
      const bool near_top = y < bounds.top + border;
      const bool near_bottom = y >= bounds.bottom - border;

      if (near_top && near_left) {
        return HTTOPLEFT;
      }

      if (near_top && near_right) {
        return HTTOPRIGHT;
      }

      if (near_bottom && near_left) {
        return HTBOTTOMLEFT;
      }

      if (near_bottom && near_right) {
        return HTBOTTOMRIGHT;
      }

      if (near_left) {
        return HTLEFT;
      }

      if (near_right) {
        return HTRIGHT;
      }

      if (near_top) {
        return HTTOP;
      }

      if (near_bottom) {
        return HTBOTTOM;
      }

      return HTCLIENT;
    }
  }

  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(
            hwnd,
            message,
            wparam,
            lparam);

    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      if (flutter_controller_) {
        flutter_controller_->engine()->ReloadSystemFonts();
      }
      break;
  }

  return Win32Window::MessageHandler(
      hwnd,
      message,
      wparam,
      lparam);
}
