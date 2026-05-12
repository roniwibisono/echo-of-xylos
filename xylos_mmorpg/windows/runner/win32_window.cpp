#include "win32_window.h"

#include <dwmapi.h>
#include <flutter_windows.h>

namespace {

// ID of the child content view
constexpr const wchar_t kWindowClassName[] = L"XYLOS_MMORPG_FLUTTER";

// Scale helper for DPI awareness
double ScaleFactorForDevice(HWND hwnd) {
  UINT dpi = FlutterDesktopGetDpiForHWND(hwnd);
  return dpi / 96.0;
}

LRESULT CALLBACK WndProcStatic(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) noexcept {
  auto* that = reinterpret_cast<Win32Window*>(::GetWindowLongPtrW(hwnd, GWLP_USERDATA));
  return that ? that->MessageHandler(hwnd, msg, wp, lp)
              : ::DefWindowProcW(hwnd, msg, wp, lp);
}

}  // namespace

Win32Window::Win32Window() {}
Win32Window::~Win32Window() { Destroy(); }

bool Win32Window::Create(const std::wstring& title,
                          const Point& origin,
                          const Size& size) {
  WNDCLASSEX wc{};
  wc.cbSize        = sizeof(WNDCLASSEX);
  wc.style         = CS_HREDRAW | CS_VREDRAW;
  wc.lpfnWndProc   = WndProcStatic;
  wc.hInstance     = ::GetModuleHandleW(nullptr);
  wc.hCursor       = ::LoadCursorW(nullptr, IDC_ARROW);
  wc.hbrBackground = reinterpret_cast<HBRUSH>(COLOR_WINDOW + 1);
  wc.lpszClassName = kWindowClassName;
  ::RegisterClassExW(&wc);

  window_handle_ = ::CreateWindowExW(
      0, kWindowClassName, title.c_str(),
      WS_OVERLAPPEDWINDOW | WS_CLIPCHILDREN,
      origin.x, origin.y,
      size.width, size.height,
      nullptr, nullptr,
      ::GetModuleHandleW(nullptr), this);

  if (!window_handle_) return false;

  ::SetWindowLongPtrW(window_handle_, GWLP_USERDATA,
                      reinterpret_cast<LONG_PTR>(this));

  // Dark mode title bar (Windows 11)
  BOOL dark = TRUE;
  ::DwmSetWindowAttribute(window_handle_,
                          DWMWA_USE_IMMERSIVE_DARK_MODE, &dark, sizeof(dark));

  if (!OnCreate()) return false;
  return true;
}

void Win32Window::Show() {
  ::ShowWindow(window_handle_, SW_SHOW);
  ::UpdateWindow(window_handle_);
}

void Win32Window::Destroy() {
  if (window_handle_) {
    ::DestroyWindow(window_handle_);
    window_handle_ = nullptr;
  }
}

void Win32Window::SetChildContent(HWND content) {
  child_content_ = content;
  ::SetParent(content, window_handle_);
  RECT frame = GetClientArea();
  ::MoveWindow(content, frame.left, frame.top,
               frame.right - frame.left, frame.bottom - frame.top, TRUE);
  ::SetFocus(child_content_);
}

HWND Win32Window::GetHandle() { return window_handle_; }

void Win32Window::SetQuitOnClose(bool quit_on_close) {
  quit_on_close_ = quit_on_close;
}

RECT Win32Window::GetClientArea() {
  RECT frame;
  ::GetClientRect(window_handle_, &frame);
  return frame;
}

bool Win32Window::OnCreate() { return true; }
void Win32Window::OnDestroy() {}

LRESULT Win32Window::MessageHandler(HWND hwnd, UINT msg,
                                    WPARAM wp, LPARAM lp) noexcept {
  switch (msg) {
    case WM_DESTROY:
      if (quit_on_close_) ::PostQuitMessage(0);
      return 0;
    case WM_SIZE: {
      RECT frame = GetClientArea();
      if (child_content_) {
        ::MoveWindow(child_content_, frame.left, frame.top,
                     frame.right - frame.left, frame.bottom - frame.top, TRUE);
      }
      return 0;
    }
    case WM_ACTIVATE:
      if (child_content_) ::SetFocus(child_content_);
      return 0;
  }
  return ::DefWindowProcW(hwnd, msg, wp, lp);
}
