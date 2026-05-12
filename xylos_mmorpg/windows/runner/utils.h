#ifndef RUNNER_UTILS_H_
#define RUNNER_UTILS_H_

#include <string>
#include <vector>

// Returns the path of the directory containing the currently running
// executable, or an empty string if unable to determine the path.
std::string GetExecutableDirectory();

// Takes a UTF-8 string and returns a wide (UTF-16) version.
std::wstring Utf8ToWide(const std::string& str);

// Retrieves any command line arguments passed to the process.
std::vector<std::string> GetCommandLineArguments();

#endif  // RUNNER_UTILS_H_
