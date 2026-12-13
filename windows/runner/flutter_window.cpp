#include "flutter_window.h"

#include <cstdio>
#include <optional>
#include <string>

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include "flutter/generated_plugin_registrant.h"
#include "resource.h"

namespace {

constexpr UINT kTrayCallbackMessage = WM_APP + 1;
constexpr UINT kTrayIconId = 1;
constexpr UINT kMenuShow = 1001;
constexpr UINT kMenuPlayPause = 1002;
constexpr UINT kMenuNext = 1003;
constexpr UINT kMenuQuit = 1004;

// APPCOMMAND_MEDIA_* values from winuser.h.
constexpr int kAppCommandNextTrack = 11;
constexpr int kAppCommandPlayPause = 14;

// The window remembers its size and position between launches. The file lives
// in %APPDATA%\niusic so it works for the portable exe and for a copied build.
std::wstring StateFilePath() {
  wchar_t buffer[MAX_PATH];
  DWORD length = GetEnvironmentVariableW(L"APPDATA", buffer, MAX_PATH);
  if (length == 0 || length >= MAX_PATH) {
    return std::wstring();
  }
  std::wstring dir = std::wstring(buffer) + L"\\niusic";
  CreateDirectoryW(dir.c_str(), nullptr);
  return dir + L"\\window_state.txt";
}

// Applies the saved rectangle only when it is sane and still on a monitor.
void RestoreWindowPlacement(HWND hwnd) {
  const std::wstring path = StateFilePath();
  if (path.empty()) {
    return;
  }
  HANDLE file = CreateFileW(path.c_str(), GENERIC_READ, FILE_SHARE_READ,
                            nullptr, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL,
                            nullptr);
  if (file == INVALID_HANDLE_VALUE) {
    return;
  }
  char data[128] = {};
  DWORD read = 0;
  ReadFile(file, data, sizeof(data) - 1, &read, nullptr);
  CloseHandle(file);
  if (read == 0) {
    return;
  }
  int x = 0;
  int y = 0;
  int width = 0;
  int height = 0;
  if (sscanf_s(data, "%d,%d,%d,%d", &x, &y, &width, &height) != 4) {
    return;
  }
  if (width < 640 || height < 480) {
    return;
  }
  RECT rect = {x, y, x + width, y + height};
  // Ignore a saved position whose monitor was disconnected.
  if (MonitorFromRect(&rect, MONITOR_DEFAULTTONULL) == nullptr) {
    return;
  }
  SetWindowPos(hwnd, nullptr, x, y, width, height,
               SWP_NOZORDER | SWP_NOACTIVATE);
}

// Saves the restored rectangle, not the maximized bounds.
void SaveWindowPlacement(HWND hwnd) {
  WINDOWPLACEMENT placement = {};
  placement.length = sizeof(placement);
  if (!GetWindowPlacement(hwnd, &placement)) {
    return;
  }
  const RECT rect = placement.rcNormalPosition;
  const std::wstring path = StateFilePath();
  if (path.empty()) {
    return;
  }
  char data[128];
  const int length =
      sprintf_s(data, sizeof(data), "%d,%d,%d,%d", rect.left, rect.top,
                rect.right - rect.left, rect.bottom - rect.top);
  if (length <= 0) {
    return;
  }
  HANDLE file = CreateFileW(path.c_str(), GENERIC_WRITE, 0, nullptr,
                            CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
  if (file == INVALID_HANDLE_VALUE) {
    return;
  }
  DWORD written = 0;
  WriteFile(file, data, static_cast<DWORD>(length), &written, nullptr);
  CloseHandle(file);
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  // Resize before the controller is created so the first frame already has
  // the restored size.
  RestoreWindowPlacement(GetHandle());
  CreateTrayIcon(GetHandle());

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  RemoveTrayIcon();
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

bool FlutterWindow::CreateTrayIcon(HWND hwnd) {
  tray_icon_.cbSize = sizeof(NOTIFYICONDATAW);
  tray_icon_.hWnd = hwnd;
  tray_icon_.uID = kTrayIconId;
  tray_icon_.uFlags = NIF_MESSAGE | NIF_ICON | NIF_TIP;
  tray_icon_.uCallbackMessage = kTrayCallbackMessage;
  tray_icon_.hIcon =
      LoadIconW(GetModuleHandle(nullptr), MAKEINTRESOURCE(IDI_APP_ICON));
  wcscpy_s(tray_icon_.szTip, L"Niusic");
  tray_active_ = Shell_NotifyIconW(NIM_ADD, &tray_icon_) == TRUE;
  return tray_active_;
}

void FlutterWindow::RemoveTrayIcon() {
  if (tray_active_) {
    Shell_NotifyIconW(NIM_DELETE, &tray_icon_);
    tray_active_ = false;
  }
}

void FlutterWindow::ShowTrayMenu(HWND hwnd) {
  HMENU menu = CreatePopupMenu();
  AppendMenuW(menu, MF_STRING, kMenuShow, L"Show Niusic");
  AppendMenuW(menu, MF_STRING, kMenuPlayPause, L"Play / pause");
  AppendMenuW(menu, MF_STRING, kMenuNext, L"Next track");
  AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  AppendMenuW(menu, MF_STRING, kMenuQuit, L"Quit");
  POINT point;
  GetCursorPos(&point);
  // Required so the menu closes when the user clicks elsewhere.
  SetForegroundWindow(hwnd);
  const UINT command = TrackPopupMenu(
      menu, TPM_RETURNCMD | TPM_RIGHTBUTTON, point.x, point.y, 0, hwnd, nullptr);
  PostMessage(hwnd, WM_NULL, 0, 0);
  DestroyMenu(menu);
  switch (command) {
    case kMenuShow:
      ShowWindow(hwnd, SW_SHOW);
      SetForegroundWindow(hwnd);
      break;
    case kMenuPlayPause:
      SendMessage(hwnd, WM_APPCOMMAND, reinterpret_cast<WPARAM>(hwnd),
                  MAKELPARAM(0, kAppCommandPlayPause));
      break;
    case kMenuNext:
      SendMessage(hwnd, WM_APPCOMMAND, reinterpret_cast<WPARAM>(hwnd),
                  MAKELPARAM(0, kAppCommandNextTrack));
      break;
    case kMenuQuit:
      quitting_ = true;
      DestroyWindow(hwnd);
      break;
  }
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
    case WM_CLOSE:
      SaveWindowPlacement(hwnd);
      if (tray_active_ && !quitting_) {
        // Keep playing in the background. The tray menu can show or quit.
        ShowWindow(hwnd, SW_HIDE);
        return 0;
      }
      break;
    case kTrayCallbackMessage: {
      switch (static_cast<UINT>(lparam) & 0xFFFF) {
        case WM_LBUTTONDBLCLK:
          ShowWindow(hwnd, SW_SHOW);
          SetForegroundWindow(hwnd);
          break;
        case WM_RBUTTONUP:
          ShowTrayMenu(hwnd);
          break;
      }
      return 0;
    }
    case WM_COPYDATA: {
      // File paths forwarded by a second launch of the exe.
      const auto* data = reinterpret_cast<const COPYDATASTRUCT*>(lparam);
      if (data == nullptr || data->dwData != 1 || !flutter_controller_) {
        break;
      }
      const auto* wide = static_cast<const wchar_t*>(data->lpData);
      const size_t count = data->cbData / sizeof(wchar_t);
      size_t start = 0;
      for (size_t i = 0; i <= count; i++) {
        if (i == count || wide[i] == L'\n' || wide[i] == L'\0') {
          if (i > start) {
            const int length = static_cast<int>(i - start);
            const int utf8_length = WideCharToMultiByte(
                CP_UTF8, 0, wide + start, length, nullptr, 0, nullptr, nullptr);
            std::string path(utf8_length, '\0');
            WideCharToMultiByte(CP_UTF8, 0, wide + start, length, &path[0],
                                utf8_length, nullptr, nullptr);
            flutter::MethodChannel<flutter::EncodableValue> channel(
                flutter_controller_->engine()->messenger(), "niusic/intent",
                &flutter::StandardMethodCodec::GetInstance());
            channel.InvokeMethod(
                "incomingPath",
                std::make_unique<flutter::EncodableValue>(path));
          }
          start = i + 1;
        }
      }
      return TRUE;
    }
    case WM_APPCOMMAND: {
      // Hardware media keys arrive here, not as normal key events.
      if (flutter_controller_) {
        flutter::MethodChannel<flutter::EncodableValue> channel(
            flutter_controller_->engine()->messenger(),
            "niusic/media_commands",
            &flutter::StandardMethodCodec::GetInstance());
        channel.InvokeMethod(
            "mediaCommand",
            std::make_unique<flutter::EncodableValue>(
                GET_APPCOMMAND_LPARAM(lparam)));
      }
      return TRUE;
    }
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
