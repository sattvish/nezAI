
#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <windows.h>

#include <memory>
#include <string>

#include "win32_window.h"

class FlutterWindow : public Win32Window {
 public:
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

 protected:
  bool OnCreate() override;
  void OnDestroy() override;

  LRESULT MessageHandler(
      HWND window,
      UINT const message,
      WPARAM const wparam,
      LPARAM const lparam) noexcept override;

 private:
  void HandleBackendMethodCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<
          flutter::MethodResult<flutter::EncodableValue>> result);

  void HandleWindowMethodCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<
          flutter::MethodResult<flutter::EncodableValue>> result);

  bool SetWindowMode(const std::string& mode);
  void AnimateWindowStep();

  bool InstallChildWindowSubclass();
  void RemoveChildWindowSubclass();

  static LRESULT CALLBACK ChildWindowProc(
      HWND window,
      UINT message,
      WPARAM wparam,
      LPARAM lparam);

  flutter::DartProject project_;

  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  std::unique_ptr<
      flutter::MethodChannel<flutter::EncodableValue>> backend_channel_;

  std::unique_ptr<
      flutter::MethodChannel<flutter::EncodableValue>> window_channel_;

  HANDLE backend_job_ = nullptr;

  HWND child_window_ = nullptr;
  WNDPROC child_original_proc_ = nullptr;

  bool panel_mode_ = false;
  bool window_animation_active_ = false;
  ULONGLONG window_animation_start_ = 0;

  int animation_start_width_ = 0;
  int animation_start_height_ = 0;
  int animation_target_width_ = 0;
  int animation_target_height_ = 0;

  // Last panel dimensions, stored in logical pixels for DPI independence.
  int last_panel_width_ = 0;
  int last_panel_height_ = 0;
  bool has_saved_panel_size_ = false;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
