# Unit Tests for tf-atom-iam-group-aws
#
# These tests use a mock provider — no real AWS calls are made.
# Run with:         terraform test -test-directory=tests/unit
# Run verbose:      terraform test -test-directory=tests/unit -verbose
# Run specific:     terraform test -test-directory=tests/unit -run "creates_when_enabled"
#
# Assertions target plan-KNOWN values only (tf-label id, resource count,
# input pass-throughs). Computed values like arn/id are unknown under a mock
# provider and are therefore NOT asserted on.

mock_provider "aws" {}

variables {
  namespace = "eg"
  stage     = "test"
  name      = "thing"
  path      = "/engineering/"
}

# ---------------------------------------------------------------------------
# Test: Module creates the IAM group when enabled (the default).
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = length(aws_iam_group.this) == 1
    error_message = "Expected exactly one aws_iam_group to be planned when enabled."
  }

  assert {
    condition     = aws_iam_group.this[0].name == "eg-test-thing"
    error_message = "IAM group name must equal the tf-label id 'eg-test-thing'."
  }

  assert {
    condition     = aws_iam_group.this[0].path == "/engineering/"
    error_message = "IAM group path must be passed through from var.path."
  }

  assert {
    condition     = output.enabled == true
    error_message = "The 'enabled' output must be true when the module is enabled."
  }

  assert {
    condition     = output.group_name == "eg-test-thing"
    error_message = "The 'group_name' output must equal the tf-label id."
  }
}

# ---------------------------------------------------------------------------
# Test: Module creates nothing when disabled.
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(aws_iam_group.this) == 0
    error_message = "No aws_iam_group should be planned when enabled = false."
  }

  assert {
    condition     = output.group_arn == null
    error_message = "The 'group_arn' output must be null when disabled."
  }

  assert {
    condition     = output.enabled == false
    error_message = "The 'enabled' output must be false when the module is disabled."
  }
}
