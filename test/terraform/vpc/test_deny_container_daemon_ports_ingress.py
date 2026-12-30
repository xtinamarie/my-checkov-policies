from pathlib import Path

from checkov.common.models.enums import CheckResult
from checkov.runner_filter import RunnerFilter
from checkov.terraform.runner import Runner
from checkov.terraform.plan_runner import Runner as TFPlanRunner

CHECKS_DIR = Path(__file__).parents[3] / "checks"
RESOURCES_DIR = Path(__file__).parents[2] / "resources" / "terraform" / "vpc" / "deny_container_daemon_ports_ingress"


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


class TestDenyContainerDaemonPortsIngress:
    """CKV_XM_AWS_VPC_8 — Security group ingress rules must not expose container runtime or control-plane ports to 0.0.0.0/0 or ::/0."""

    CHECK_ID = "CKV_XM_AWS_VPC_8"

    def test_compliant_ingress_rules_pass(self):
        results = _scan_by_resource(RESOURCES_DIR / "pass", self.CHECK_ID)
        assert len(results) == 7
        assert results["aws_vpc_security_group_ingress_rule.pass_public_https"] == CheckResult.PASSED
        assert results["aws_vpc_security_group_ingress_rule.pass_private_docker_tls"] == CheckResult.PASSED
        assert results["aws_security_group_rule.pass_source_sg_kubelet"] == CheckResult.PASSED
        assert results["aws_security_group_rule.pass_egress_rule"] == CheckResult.PASSED
        assert results["aws_vpc_security_group_ingress_rule.pass_boundary_slash_8"] == CheckResult.PASSED
        assert results["aws_vpc_security_group_ingress_rule.pass_v2_referenced_sg"] == CheckResult.PASSED
        assert results["aws_vpc_security_group_ingress_rule.pass_v2_all_protocols_private"] == CheckResult.PASSED

    def test_non_compliant_ingress_rules_fail(self):
        results = _scan_by_resource(RESOURCES_DIR / "fail", self.CHECK_ID)
        assert len(results) == 10
        assert CheckResult.PASSED not in results.values()
        assert results["aws_vpc_security_group_ingress_rule.fail_docker_2375"] == CheckResult.FAILED
        assert results["aws_vpc_security_group_ingress_rule.fail_ipv6_kubelet_10250"] == CheckResult.FAILED
        assert results["aws_vpc_security_group_ingress_rule.fail_range_overlapping_6443"] == CheckResult.FAILED
        assert results["aws_security_group_rule.fail_sgr_etcd"] == CheckResult.FAILED
        assert results["aws_vpc_security_group_ingress_rule.fail_boundary_slash_7"] == CheckResult.FAILED
        assert results["aws_security_group_rule.fail_sgr_split_cidr"] == CheckResult.FAILED
        assert results["aws_security_group_rule.fail_sgr_all_protocols"] == CheckResult.FAILED
        assert results["aws_security_group_rule.fail_sgr_protocol_all"] == CheckResult.FAILED
        assert results["aws_vpc_security_group_ingress_rule.fail_v2_all_protocols"] == CheckResult.FAILED
        assert results["aws_security_group_rule.fail_sgr_ipv6_public"] == CheckResult.FAILED

    def test_compliant_ingress_rules_pass_plan(self):
        results = _scan_plan_by_resource(RESOURCES_DIR / "pass" / "tfplan.json", self.CHECK_ID)
        assert len(results) == 7
        assert results["aws_vpc_security_group_ingress_rule.pass_public_https"] == CheckResult.PASSED
        assert results["aws_vpc_security_group_ingress_rule.pass_private_docker_tls"] == CheckResult.PASSED
        assert results["aws_security_group_rule.pass_source_sg_kubelet"] == CheckResult.PASSED
        assert results["aws_security_group_rule.pass_egress_rule"] == CheckResult.PASSED
        assert results["aws_vpc_security_group_ingress_rule.pass_boundary_slash_8"] == CheckResult.PASSED
        assert results["aws_vpc_security_group_ingress_rule.pass_v2_referenced_sg"] == CheckResult.PASSED
        assert results["aws_vpc_security_group_ingress_rule.pass_v2_all_protocols_private"] == CheckResult.PASSED

    def test_non_compliant_ingress_rules_fail_plan(self):
        results = _scan_plan_by_resource(RESOURCES_DIR / "fail" / "tfplan.json", self.CHECK_ID)
        assert len(results) == 10
        assert CheckResult.PASSED not in results.values()
        assert results["aws_vpc_security_group_ingress_rule.fail_docker_2375"] == CheckResult.FAILED
        assert results["aws_vpc_security_group_ingress_rule.fail_ipv6_kubelet_10250"] == CheckResult.FAILED
        assert results["aws_vpc_security_group_ingress_rule.fail_range_overlapping_6443"] == CheckResult.FAILED
        assert results["aws_security_group_rule.fail_sgr_etcd"] == CheckResult.FAILED
        assert results["aws_vpc_security_group_ingress_rule.fail_boundary_slash_7"] == CheckResult.FAILED
        assert results["aws_security_group_rule.fail_sgr_split_cidr"] == CheckResult.FAILED
        assert results["aws_security_group_rule.fail_sgr_all_protocols"] == CheckResult.FAILED
        assert results["aws_security_group_rule.fail_sgr_protocol_all"] == CheckResult.FAILED
        assert results["aws_vpc_security_group_ingress_rule.fail_v2_all_protocols"] == CheckResult.FAILED
        assert results["aws_security_group_rule.fail_sgr_ipv6_public"] == CheckResult.FAILED

    def test_rule_inside_module_passes(self):
        results = _scan_by_resource(RESOURCES_DIR / "module", self.CHECK_ID)
        assert len(results) == 1
        assert list(results.values()) == [CheckResult.PASSED]
        assert any("aws_vpc_security_group_ingress_rule.module_private_k8s_api" in k for k in results)

    def test_non_vpc_resources_ignored(self):
        results = _scan_by_resource(RESOURCES_DIR / "non_vpc", self.CHECK_ID)
        assert results == {}

    def test_unresolved_variable_drops_from_directory_scan(self):
        results = _scan_by_resource(RESOURCES_DIR / "unresolved_var", self.CHECK_ID)
        assert results == {}
