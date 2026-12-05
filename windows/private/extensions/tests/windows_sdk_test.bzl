"""Unit tests for the windows_sdk module extension helpers."""

load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load("//windows/private/extensions:windows_sdk.bzl", "windows_sdk_testing")

def _metadata_for(root_module_has_non_dev_dependency):
    captured = {}

    def extension_metadata(**kwargs):
        captured.update(kwargs)
        return struct(**kwargs)

    windows_sdk_testing.extension_metadata(
        struct(
            root_module_has_non_dev_dependency = root_module_has_non_dev_dependency,
            extension_metadata = extension_metadata,
        ),
        "windows_sdk",
    )
    return captured

def _reproducible_test_impl(ctx):
    env = unittest.begin(ctx)
    asserts.equals(env, True, _metadata_for(True).get("reproducible"))
    asserts.equals(env, True, _metadata_for(False).get("reproducible"))
    return unittest.end(env)

_reproducible_test = unittest.make(_reproducible_test_impl)

def _direct_deps_test_impl(ctx):
    env = unittest.begin(ctx)
    prod = _metadata_for(True)
    asserts.equals(env, ["windows_sdk"], prod["root_module_direct_deps"])
    asserts.equals(env, [], prod["root_module_direct_dev_deps"])
    dev = _metadata_for(False)
    asserts.equals(env, [], dev["root_module_direct_deps"])
    asserts.equals(env, ["windows_sdk"], dev["root_module_direct_dev_deps"])
    return unittest.end(env)

_direct_deps_test = unittest.make(_direct_deps_test_impl)

def windows_sdk_test_suite(name):
    unittest.suite(
        name,
        _reproducible_test,
        _direct_deps_test,
    )
