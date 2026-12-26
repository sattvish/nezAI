
#include "flutter_window.h"

#include <dwmapi.h>

#include <cmath>
#include <cstdint>
#include <optional>
#include <string>
#include <utility>
#include <variant>

#include "flutter/generated_plugin_registrant.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  // Extend the DWM glass frame through the client area.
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

  flutter_controller_->engine()->SetNextFrameCallback([this]() {
    this->Show();
  });

  flutter_controller_->ForceRedraw();

  return true;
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

  const UINT dpi = GetDpiForWindow(window);
  const double scale_factor = dpi == 0 ? 1.0 : dpi / 96.0;

  // Give the orb enough transparent space for its outer glow.
  const int logical_width = mode == "orb" ? 144 : 440;
  const int logical_height = mode == "orb" ? 144 : 640;

  const int width =
      static_cast<int>(std::round(logical_width * scale_factor));

  const int height =
      static_cast<int>(std::round(logical_height * scale_factor));

  // Preserve the window's top-left position.
  if (!SetWindowPos(
          window,
          nullptr,
          bounds.left,
          bounds.top,
          width,
          height,
          SWP_NOZORDER | SWP_NOACTIVATE | SWP_FRAMECHANGED)) {
    return false;
  }

  // Explicitly synchronize the Flutter child view with the new
  // native client dimensions.
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->ForceRedraw();

  RedrawWindow(
      window,
      nullptr,
      nullptr,
      RDW_INVALIDATE | RDW_ALLCHILDREN);

  return true;
}

void FlutterWindow::OnDestroy() {
  backend_channel_.reset();
  window_channel_.reset();

  flutter_controller_.reset();

  // Closing this handle terminates the owned Python backend.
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
