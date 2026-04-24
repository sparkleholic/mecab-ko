cmake_minimum_required(VERSION 3.10)
project(mecab-ko VERSION 0.9.2 LANGUAGES C CXX)

set(DIC_VERSION "102")
set(PACKAGE "mecab")
set(PACKAGE_BUGREPORT "")
set(PACKAGE_NAME "mecab")
set(PACKAGE_STRING "mecab 0.996/ko-0.9.2")
set(PACKAGE_TARNAME "mecab")
set(PACKAGE_URL "")
set(PACKAGE_VERSION "0.996/ko-0.9.2")
set(VERSION "0.996/ko-0.9.2")

include(CheckIncludeFile)
include(CheckFunctionExists)
include(CheckLibraryExists)
include(CheckTypeSize)
include(CheckCSourceCompiles)
include(CheckCXXSourceCompiles)
include(TestBigEndian)

check_include_file(ctype.h HAVE_CTYPE_H)
check_include_file(dirent.h HAVE_DIRENT_H)
check_include_file(fcntl.h HAVE_FCNTL_H)
check_include_file(inttypes.h HAVE_INTTYPES_H)
check_include_file(io.h HAVE_IO_H)
check_include_file(memory.h HAVE_MEMORY_H)
check_include_file(stdint.h HAVE_STDINT_H)
check_include_file(stdlib.h HAVE_STDLIB_H)
check_include_file(strings.h HAVE_STRINGS_H)
check_include_file(string.h HAVE_STRING_H)
check_include_file(sys/mman.h HAVE_SYS_MMAN_H)
check_include_file(sys/param.h HAVE_SYS_PARAM_H)
check_include_file(sys/stat.h HAVE_SYS_STAT_H)
check_include_file(sys/times.h HAVE_SYS_TIMES_H)
check_include_file(sys/types.h HAVE_SYS_TYPES_H)
check_include_file(unistd.h HAVE_UNISTD_H)
check_include_file(windows.h HAVE_WINDOWS_H)
check_include_file(pthread.h HAVE_PTHREAD_H)

check_function_exists(getenv HAVE_GETENV)
check_function_exists(getpagesize HAVE_GETPAGESIZE)
check_function_exists(mmap HAVE_MMAP)
check_function_exists(opendir HAVE_OPENDIR)

check_library_exists(pthread pthread_create "" HAVE_LIBPTHREAD)

test_big_endian(WORDS_BIGENDIAN)

check_type_size(char SIZEOF_CHAR)
check_type_size(short SIZEOF_SHORT)
check_type_size(int SIZEOF_INT)
check_type_size(long SIZEOF_LONG)
check_type_size("long long" SIZEOF_LONG_LONG)
check_type_size(size_t SIZEOF_SIZE_T)

set(CMAKE_REQUIRED_LIBRARIES pthread)
check_cxx_source_compiles("
__thread int a = 0;
int main() { a = 10; return 0; }
" HAVE_TLS_KEYWORD)

check_cxx_source_compiles("
#include <sched.h>
int main() {
  int a = 10;
  __sync_fetch_and_add(&a, 10);
  __sync_val_compare_and_swap(&a, 0, 10);
  return 0;
}
" HAVE_GCC_ATOMIC_OPS)

check_cxx_source_compiles("
#include <libkern/OSAtomic.h>
int main() {
  int a = 10;
  OSAtomicAdd32(10, &a);
  return 0;
}
" HAVE_OSX_ATOMIC_OPS)

# Iconv check
find_package(Iconv)
if(Iconv_FOUND)
    set(HAVE_ICONV 1)
    set(ICONV_CONST "") # Most modern iconv use const char** or char**
    # Check if iconv needs const
    check_cxx_source_compiles("
    #include <iconv.h>
    int main() {
        iconv_t cd = iconv_open(\"\", \"\");
        const char *in = \"\";
        char *out = \"\";
        size_t inl = 0, outl = 0;
        iconv(cd, &in, &inl, &out, &outl);
        return 0;
    }
    " ICONV_SECOND_ARG_IS_CONST)
    if(ICONV_SECOND_ARG_IS_CONST)
        set(ICONV_CONST "const")
    endif()
endif()

set(MECAB_DEFAULT_RC "${CMAKE_INSTALL_PREFIX}/etc/mecabrc")
if(WIN32)
    set(MECAB_DEFAULT_RC "C:\\\\Program Files\\\\mecab\\\\etc\\\\mecabrc")
endif()

option(ENABLE_UTF8_ONLY "Use UTF-8 only" OFF)
if(ENABLE_UTF8_ONLY)
    add_definitions(-DMECAB_USE_UTF8_ONLY)
endif()

configure_file(config.h.cmake config.h)

add_subdirectory(src)
