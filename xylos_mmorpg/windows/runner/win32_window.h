#ifndef RUNNER_WIN32_WINDOW_H_
#define RUNNER_WIN32_WINDOW_H_

#include <windows.h>
#include <functional>
#include <memory>
#include <string>

// A class abstraction for a high DPI-aware Win32 Window.
// Intended to be inherited from by classes that wish to specialize with
// custom logic and the handling of native Win32 messages.
class Win32Window {
 public:
  struct Point { unsigned int x, y; };
  struct Size  { unsigned int width, height; };

  Win32Window();
  virtual ~Win32Window();

  // Creates a Win32 window with |title|, |origin|, |size|.
  bool Create(const std::wstring& title, const Point& origin, const Size& size);

  // Releases native resources associated with the window.
  void Destroy();

  // Inserts |content| as a child window of the Win32 window.
  void SetChildContent(HWND content);

  // Returns the backing window handle to enable clients to set icon and other
  // window properties.
  HWND GetHandle();

  // If true, closing the window will exit the application.
  void SetQuitOnClose(bool quit_on_close);

  // Return a RECT representing the bounds of the current client area.
  RECT GetClientArea();

 protected:
  // Override this to handle Win32 window messages.
  virtual LRESULT
  MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                 LPARAM const lparam) noexcept;

  // Called when Create is called, before the window is shown.
  virtual bool OnCreate();

  // Called when Destroy is called.
  virtual void OnDestroy();

  void Show();

 private:
  friend class WindowClassRegistrar;

  // OS callback called by message pump.
  static LRESULT CALLBACK WndProc(HWND const window,
                                  UINT const message,
                                  WPARAM const wparam,
                                  LPARAM const lparam) noexcept;

  // Retrieves a class instance pointer for |window|.
  static Win32Window* GetThisFromHandle(HWND const window) noexcept;

  bool quit_on_close_ = false;

  // window handle for top level window.
  HWND window_handle_ = nullptr;

  // window handle for hosted content.
  HWND child_content_ = nullptr;
};

#endif  // RUNNER_WIN32_WINDOW_H_
