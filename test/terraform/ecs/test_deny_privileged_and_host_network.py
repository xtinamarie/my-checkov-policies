from pathlib import Path

from checkov.common.models.enums import CheckResult
from checkov.runner_filter import RunnerFilter
from checkov.terraform.runner import Runner
from checkov.terraform.plan_runner import Runner as TFPlanRunner

CHECKS_DIR = Path(__file__).parents[3] / "checks"
RESOURCES_DIR = Path(__file__).parents[2] / "resources" / "terraform" / "ecs" / "deny_privileged_and_host_network"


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


class TestDenyPrivilegedAndHostNetwork:
    """CKV_XM_AWS_ECS_71 — ECS task definitions must not run privileged containers or use host network mode."""

    CHECK_ID = "CKV_XM_AWS_ECS_71"

    def test_compliant_tasks_pass(self):
        results = _scan_by_resource(RESOURCES_DIR / "pass", self.CHECK_ID)
        assert len(results) == 2
        assert results["aws_ecs_task_definition.pass_awsvpc_non_privileged"] == CheckResult.PASSED
        assert results["aws_ecs_task_definition.pass_defaults"] == CheckResult.PASSED

    def test_non_compliant_tasks_fail(self):
        results = _scan_by_resource(RESOURCES_DIR / "fail", self.CHECK_ID)
        assert len(results) == 3
        assert CheckResult.PASSED not in results.values()
        assert results["aws_ecs_task_definition.fail_privileged_container"] == CheckResult.FAILED
        assert results["aws_ecs_task_definition.fail_mixed_privileged"] == CheckResult.FAILED
        assert results["aws_ecs_task_definition.fail_host_network"] == CheckResult.FAILED

    def test_compliant_tasks_pass_plan(self):
        results = _scan_plan_by_resource(RESOURCES_DIR / "pass" / "tfplan.json", self.CHECK_ID)
        assert len(results) == 2
        assert results["aws_ecs_task_definition.pass_awsvpc_non_privileged"] == CheckResult.PASSED
        assert results["aws_ecs_task_definition.pass_defaults"] == CheckResult.PASSED

    def test_non_compliant_tasks_fail_plan(self):
        results = _scan_plan_by_resource(RESOURCES_DIR / "fail" / "tfplan.json", self.CHECK_ID)
        assert len(results) == 3
        assert CheckResult.PASSED not in results.values()
        assert results["aws_ecs_task_definition.fail_privileged_container"] == CheckResult.FAILED
        assert results["aws_ecs_task_definition.fail_mixed_privileged"] == CheckResult.FAILED
        assert results["aws_ecs_task_definition.fail_host_network"] == CheckResult.FAILED

    def test_task_inside_module_passes(self):
        results = _scan_by_resource(RESOURCES_DIR / "module", self.CHECK_ID)
        assert len(results) == 1
        assert list(results.values()) == [CheckResult.PASSED]
        assert any("aws_ecs_task_definition.module_task" in k for k in results)

    def test_non_ecs_resources_ignored(self):
        results = _scan_by_resource(RESOURCES_DIR / "non_ecs", self.CHECK_ID)
        assert results == {}

    def test_unresolved_variable_drops_from_directory_scan(self):
        results = _scan_by_resource(RESOURCES_DIR / "unresolved_var", self.CHECK_ID)
        assert results == {}
