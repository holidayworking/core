import { GithubActionsIdentityProvider, GithubActionsRole } from "aws-cdk-github-oidc";
import * as cdk from "aws-cdk-lib";
import { Policy, PolicyStatement } from "aws-cdk-lib/aws-iam";
import { Construct } from "constructs";

interface GithubActionsOidcStackProps extends cdk.StackProps {
  readonly targetAccountIds: string[];
}

export class GithubActionsOidcStack extends cdk.Stack {
  constructor(scope: Construct, id: string, props: GithubActionsOidcStackProps) {
    super(scope, id, props);

    const provider = new GithubActionsIdentityProvider(this, "Provider");

    const qualifier = cdk.DefaultStackSynthesizer.DEFAULT_QUALIFIER;

    const cdkRoleArns = (kinds: string[]) =>
      [this.account, ...props.targetAccountIds].flatMap((accountId) =>
        [this.region, "us-east-1"].flatMap((region) =>
          kinds.map(
            (kind) =>
              `arn:aws:iam::${accountId}:role/cdk-${qualifier}-${kind}-role-${accountId}-${region}`,
          ),
        ),
      );

    const deployKinds = ["deploy", "file-publishing", "image-publishing", "lookup"];

    // Only pushes to main deploy. Pull requests run dependency code before review, so they
    // get a separate role that can only assume the read-only lookup role (`cdk diff --method=template`).
    const roles = [
      // shortcut: the old role trusts every ref; delete it once the workflows use github-actions-deploy.
      { id: "Role", policyId: "AssumeRolePolicy", roleName: "github-actions", kinds: deployKinds },
      {
        id: "DeployRole",
        policyId: "DeployRoleAssumeRolePolicy",
        roleName: "github-actions-deploy",
        filter: "ref:refs/heads/main",
        kinds: deployKinds,
      },
      {
        id: "TestRole",
        policyId: "TestRoleAssumeRolePolicy",
        roleName: "github-actions-test",
        filter: "pull_request",
        kinds: ["lookup"],
      },
    ];

    for (const { id, policyId, roleName, filter, kinds } of roles) {
      const role = new GithubActionsRole(this, id, {
        filter,
        owner: "holidayworking",
        provider,
        repo: "core",
        roleName,
      });

      role.attachInlinePolicy(
        new Policy(this, policyId, {
          statements: [
            new PolicyStatement({
              actions: ["sts:AssumeRole"],
              resources: cdkRoleArns(kinds),
            }),
          ],
        }),
      );
    }
  }
}
