"""Unit tests for the msvc_runtime module extension helpers."""

load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load("//windows/private/extensions:msvc_runtime.bzl", "msvc_runtime_testing")

_ROOT = "/sysroot/Contents/VC/Tools/MSVC/14.50.35717"

def _basename(path):
    return path[path.rfind("/") + 1:]

def _prune(children, expected_names):
    """Runs _keep_only_children on an in-memory directory.

    Returns:
      The sorted names left in the directory afterwards.
    """
    remaining = {name: True for name in children}

    def delete(path):
        remaining.pop(_basename(path))

    def rename(src, dst):
        remaining.pop(_basename(src))
        remaining[_basename(dst)] = True

    msvc_runtime_testing.keep_only_children(
        struct(delete = delete, rename = rename),
        struct(
            exists = True,
            is_dir = True,
            readdir = lambda: [_ROOT + "/" + name for name in sorted(remaining)],
            get_child = lambda name: _ROOT + "/" + name,
        ),
        expected_names,
    )
    return sorted(remaining)

def _keeps_exact_case_match_test_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, ["include", "lib"], _prune(["include", "lib", "bin"], ["include", "lib"]))
    return unittest.end(env)

_keeps_exact_case_match_test = unittest.make(_keeps_exact_case_match_test_impl)

def _renames_differently_cased_children_test_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, ["include", "lib"], _prune(["Include", "LIB", "bin"], ["include", "lib"]))
    return unittest.end(env)

_renames_differently_cased_children_test = unittest.make(_renames_differently_cased_children_test_impl)

def _renames_to_the_expected_spelling_test_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, ["Contents"], _prune(["contents", "other"], ["Contents"]))
    return unittest.end(env)

_renames_to_the_expected_spelling_test = unittest.make(_renames_to_the_expected_spelling_test_impl)

def msvc_runtime_test_suite(name):
    unittest.suite(
        name,
        _keeps_exact_case_match_test,
        _renames_differently_cased_children_test,
        _renames_to_the_expected_spelling_test,
    )
