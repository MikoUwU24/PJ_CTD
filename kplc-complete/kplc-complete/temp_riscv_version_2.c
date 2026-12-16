#include <stdio.h>

#ifdef _WIN32
#include <fcntl.h>
#include <io.h>
#include <windows.h>
#endif

FILE* openTemporaryAssembly(void) {
#ifdef _WIN32
  char directory[MAX_PATH];
  char path[MAX_PATH];
  DWORD length = GetTempPathA(MAX_PATH, directory);
  int fd;
  FILE* stream;

  /* The Windows CRT's tmpfile() can try the root of the drive. */
  if (length == 0 || length >= MAX_PATH ||
      GetTempFileNameA(directory, "kpl", 0, path) == 0) return NULL;
  fd = _open(path, _O_RDWR | _O_BINARY | _O_TEMPORARY);
  if (fd == -1) {
    DeleteFileA(path);
    return NULL;
  }
  stream = _fdopen(fd, "w+b");
  if (!stream) _close(fd);
  return stream;
#else
  return tmpfile();
#endif
}
