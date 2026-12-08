from pathlib import Path

from checkov.common.models.enums import CheckResult
from checkov.runner_filter import RunnerFilter
from checkov.terraform.runner import Runner
from checkov.terraform.plan_runner import Runner as TFPlanRunner

CHECKS_DIR = Path(__file__).parents[3] / "checks"
RESOURCES_DIR = Path(__file__).parents[2] / "resources" / "terraform" / "ec2" / "deny_static_ssh_key_pair"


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


class TestDenyStaticSshKeyPair:
    """CKV_XM_AWS_EC2_62 — EC2 instances and launch templates must not attach static SSH key pairs."""

    CHECK_ID = "CKV_XM_AWS_EC2_62"

    def test_instances_without_static_key_pass(self):
        results = _scan_by_resource(RESOURCES_DIR / "pass", self.CHECK_ID)
        assert len(results) == 3
        assert results["aws_instance.pass_ssm_no_key"] == CheckResult.PASSED
        assert results["aws_instance.pass_empty_key"] == CheckResult.PASSED
        assert results["aws_launch_template.pass_lt_no_key"] == CheckResult.PASSED

    def test_instances_with_static_key_fail(self):
        results = _scan_by_resource(RESOURCES_DIR / "fail", self.CHECK_ID)
        assert len(results) == 2
        assert CheckResult.PASSED not in results.values()
        assert results["aws_instance.fail_static_key"] == CheckResult.FAILED
        assert results["aws_launch_template.fail_lt_static_key"] == CheckResult.FAILED

    def test_instances_without_static_key_pass_plan(self):
        results = _scan_plan_by_resource(RESOURCES_DIR / "pass" / "tfplan.json", self.CHECK_ID)
        assert len(results) == 3
        assert results["aws_instance.pass_ssm_no_key"] == CheckResult.PASSED
        assert results["aws_instance.pass_empty_key"] == CheckResult.PASSED
        assert results["aws_launch_template.pass_lt_no_key"] == CheckResult.PASSED

    def test_instances_with_static_key_fail_plan(self):
        results = _scan_plan_by_resource(RESOURCES_DIR / "fail" / "tfplan.json", self.CHECK_ID)
        assert len(results) == 2
        assert CheckResult.PASSED not in results.values()
        assert results["aws_instance.fail_static_key"] == CheckResult.FAILED
        assert results["aws_launch_template.fail_lt_static_key"] == CheckResult.FAILED

    def test_instance_inside_module_passes(self):
        results = _scan_by_resource(RESOURCES_DIR / "module", self.CHECK_ID)
        assert len(results) == 1
        assert list(results.values()) == [CheckResult.PASSED]
        assert any("aws_instance.module_instance" in k for k in results)

    def test_non_ec2_resources_ignored(self):
        results = _scan_by_resource(RESOURCES_DIR / "non_ec2", self.CHECK_ID)
        assert results == {}

    def test_unresolved_variable_fails_directory_scan(self):
        results = _scan_by_resource(RESOURCES_DIR / "unresolved_var", self.CHECK_ID)
        assert results == {"aws_instance.unresolved_var_instance": CheckResult.FAILED}
