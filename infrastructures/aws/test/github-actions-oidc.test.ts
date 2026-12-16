import { App } from "aws-cdk-lib";
import { Template } from "aws-cdk-lib/assertions";
import { expect, test } from "vite-plus/test";

import { GithubActionsOidcStack } from "../lib/github-actions-oidc-stack.ts";
import snapshotPlugin from "./snapshot-plugin.ts";

expect.addSnapshotSerializer(snapshotPlugin);

test("snapshot", () => {
  const app = new App();

  const stack = new GithubActionsOidcStack(app, "GithubActionsOidc", {
    targetAccountIds: ["123456789012"],
  });

  const template = Template.fromStack(stack);
  expect(template).toMatchSnapshot();
});

test("only main can deploy; pull requests can only assume the lookup role", () => {
  const app = new App();

  const stack = new GithubActionsOidcStack(app, "GithubActionsOidc", {
    env: { account: "111111111111", region: "ap-northeast-1" },
    targetAccountIds: ["123456789012"],
  });

  const template = Template.fromStack(stack);
  const trustedSubject = (roleName: string) =>
    Object.values(template.findResources("AWS::IAM::Role", { Properties: { RoleName: roleName } }))
      .map((role) => role.Properties.AssumeRolePolicyDocument.Statement[0].Condition)
      .map((condition) => condition.StringLike["token.actions.githubusercontent.com:sub"]);
  const assumableRoles = (policyId: string) =>
    Object.entries(template.findResources("AWS::IAM::Policy"))
      .filter(([logicalId]) => logicalId.startsWith(policyId))
      .flatMap(([, policy]) => policy.Properties.PolicyDocument.Statement[0].Resource as string[]);

  expect(trustedSubject("github-actions-deploy")).toEqual([
    "repo:holidayworking/core:ref:refs/heads/main",
  ]);
  expect(trustedSubject("github-actions-test")).toEqual(["repo:holidayworking/core:pull_request"]);
  expect(assumableRoles("TestRoleAssumeRolePolicy")).toEqual([
    "arn:aws:iam::111111111111:role/cdk-hnb659fds-lookup-role-111111111111-ap-northeast-1",
    "arn:aws:iam::111111111111:role/cdk-hnb659fds-lookup-role-111111111111-us-east-1",
    "arn:aws:iam::123456789012:role/cdk-hnb659fds-lookup-role-123456789012-ap-northeast-1",
    "arn:aws:iam::123456789012:role/cdk-hnb659fds-lookup-role-123456789012-us-east-1",
  ]);
});
