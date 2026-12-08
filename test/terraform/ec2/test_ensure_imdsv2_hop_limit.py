from pathlib import Path

from checkov.common.models.enums import CheckResult
from checkov.runner_filter import RunnerFilter
from checkov.terraform.runner import Runner
from checkov.terraform.plan_runner import Runner as TFPlanRunner

CHECKS_DIR = Path(__file__).parents[3] / "checks"
RESOURCES_DIR = Path(__file__).parents[2] / "resources" / "terraform" / "ec2" / "ensure_imdsv2_hop_limit"


def _scan_by_resource(tf_dir: Path, check_id: str) -> dict[str, CheckResult]:
    runner = Runner()
    report = runner.run(
        root_folder=str(tf_dir),
        external_checks_dir=[str(CHECKS_DIR)],
        runner_filter=RunnerFilter(checks=[check_id]),
    )
    return {r.resource: r.check_result["result"] for r in report.passed_checks + report.failed_checks}


def _scan_plan_by_resource(plan_file: Path, check_id: str) -> dict[str, CheckResult]:
    runner = TFPlanRunner()
    report = runner.run(
        files=[str(plan_file)],
        external_checks_dir=[str(CHECKS_DIR)],
        runner_filter=RunnerFilter(checks=[check_id]),
    )
    return {r.resource: r.check_result["result"] for r in report.passed_checks + report.failed_checks}


class TestEnsureImdsv2HopLimit:
    """CKV_XM_AWS_EC2_6 — EC2 instances and launch templates must disable IMDS or enforce IMDSv2 with hop limit 1."""

    CHECK_ID = "CKV_XM_AWS_EC2_6"

    def test_compliant_metadata_options_pass(self):
        results = _scan_by_resource(RESOURCES_DIR / "pass", self.CHECK_ID)
        assert len(results) == 3
        assert results["aws_instance.pass_imdsv2_hop1"] == CheckResult.PASSED
        assert results["aws_instance.pass_imds_disabled"] == CheckResult.PASSED
        assert results["aws_launch_template.pass_lt_imdsv2_hop1"] == CheckResult.PASSED

    def test_non_compliant_metadata_options_fail(self):
        results = _scan_by_resource(RESOURCES_DIR / "fail", self.CHECK_ID)
        assert len(results) == 5
        assert CheckResult.PASSED not in results.values()
        assert results["aws_instance.fail_missing_metadata_options"] == CheckResult.FAILED
        assert results["aws_instance.fail_hop_limit_2"] == CheckResult.FAILED
        assert results["aws_instance.fail_imdsv1_optional"] == CheckResult.FAILED
        assert results["aws_launch_template.fail_lt_missing_metadata"] == CheckResult.FAILED
        assert results["aws_launch_template.fail_lt_hop_limit_2"] == CheckResult.FAILED

    def test_compliant_metadata_options_pass_plan(self):
        results = _scan_plan_by_resource(RESOURCES_DIR / "pass" / "tfplan.json", self.CHECK_ID)
        assert len(results) == 3
        assert results["aws_instance.pass_imdsv2_hop1"] == CheckResult.PASSED
        assert results["aws_instance.pass_imds_disabled"] == CheckResult.PASSED
        assert results["aws_launch_template.pass_lt_imdsv2_hop1"] == CheckResult.PASSED

    def test_non_compliant_metadata_options_fail_plan(self):
        results = _scan_plan_by_resource(RESOURCES_DIR / "fail" / "tfplan.json", self.CHECK_ID)
        assert len(results) == 5
        assert CheckResult.PASSED not in results.values()
        assert results["aws_instance.fail_missing_metadata_options"] == CheckResult.FAILED
        assert results["aws_instance.fail_hop_limit_2"] == CheckResult.FAILED
        assert results["aws_instance.fail_imdsv1_optional"] == CheckResult.FAILED
        assert results["aws_launch_template.fail_lt_missing_metadata"] == CheckResult.FAILED
        assert results["aws_launch_template.fail_lt_hop_limit_2"] == CheckResult.FAILED

    def test_instance_inside_module_passes(self):
        results = _scan_by_resource(RESOURCES_DIR / "module", self.CHECK_ID)
        assert len(results) == 1
        assert list(results.values()) == [CheckResult.PASSED]
        assert any("aws_instance.module_instance" in k for k in results)

    def test_non_ec2_resources_ignored(self):
        results = _scan_by_resource(RESOURCES_DIR / "non_ec2", self.CHECK_ID)
        assert results == {}

    def test_unresolved_variable_drops_from_directory_scan(self):
        results = _scan_by_resource(RESOURCES_DIR / "unresolved_var", self.CHECK_ID)
        assert results == {}
