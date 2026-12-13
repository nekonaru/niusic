#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include <string>

#include "flutter_window.h"
#include "utils.h"

namespace {

// Forwards file arguments to the running instance and focuses it, so opening
// a file while Niusic is in the tray does not start a second process.
bool ActivateRunningInstance(const std::vector<std::string>& arguments) {
  HWND existing = ::FindWindowW(nullptr, L"niusic");
  if (existing == nullptr) {
    return false;
  }
  std::string joined;
  for (const auto& argument : arguments) {
    if (argument.empty() || argument[0] == '-') {
      continue;
    }
    if (!joined.empty()) {
      joined += "\n";
    }
    joined += argument;
  }
  if (!joined.empty()) {
    const int wide_length = ::MultiByteToWideChar(
        CP_UTF8, 0, joined.c_str(), -1, nullptr, 0);
    if (wide_length > 0) {
      std::wstring wide(wide_length, L'\0');
      ::MultiByteToWideChar(CP_UTF8, 0, joined.c_str(), -1, &wide[0],
                            wide_length);
      COPYDATASTRUCT data = {};
      data.dwData = 1;
      data.cbData =
          static_cast<DWORD>(wide.size() * sizeof(wchar_t));
      data.lpData = const_cast<wchar_t*>(wide.c_str());
      ::SendMessageW(existing, WM_COPYDATA, 0,
                     reinterpret_cast<LPARAM>(&data));
    }
  }
  ::ShowWindow(existing, SW_SHOW);
  ::SetForegroundWindow(existing);
  return true;
}

}  // namespace

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  if (ActivateRunningInstance(command_line_arguments)) {
    ::CoUninitialize();
    return EXIT_SUCCESS;
  }

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.Create(L"niusic", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}
