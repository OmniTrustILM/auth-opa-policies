# ILM Auth OPA policies

> This repository is part of the commercial open-source project ILM. The [ILM repository](https://github.com/OmniTrustILM/ilm) contains the contribution guide.

This repository contains OPA policies for external evaluation of `Auth` service permissions served for [OPA](https://www.openpolicyagent.org/).

The following policies are available to evaluate permissions:

| Policy                                           | Short description                                                                                                                                                                                         |
|--------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| [Method policy](policies/method_policy.rego)     | Contains rules for evaluation of permissions to perform actions on resources, optionally with specified objects UUIDs                                                                                     |
| [Objects policy](policies/objects_policy.rego)   | Contains rules for evaluation of permissions for actions on resources at object level and provides a list of UUIDs for which the requested action is permitted on the resource and for which it is denied |

OPA can periodically download bundles of policies and data from remote HTTP servers. The policies and data are loaded on the fly without requiring a restart of OPA.
Once the policies and data have been loaded, they are enforced immediately.

## Input to OPA evaluation

The input data is needed for OPA policy to successfully evaluate permissions for the user and provide decision. When no input is provided, decision is denied by default.

Input data should contain at least information about the user, associated roles, requested resources to access and execute operation, and permissions.

You can find sample input here: [input.json](samples/input.json).

## Docker container

Policies in this repository can be used as a `docker` container which runs `nginx` HTTP server hosting policies acting as HTTP bundle server for OPA agent.

Pull `hub.omnitrustregistry.com/ilm/auth-opa-policies:<tag>` from the OmniTrust registry, replacing `<tag>` with the release tag you want to deploy.

> **Note**
> Open policy agent runs as a sidecar for the platform. It exposes the OPA policies locally and automatically synchronize policies.

## Helm chart

The [Helm chart](deploy/charts/auth-opa-policies/README.md) deploys this container. It is published to
`oci://hub.omnitrustregistry.com/ilm-helm/auth-opa-policies`. A change of the chart on `main` publishes its `-develop`
version and moves the version `0.0.0` to it.

## Releasing

The git tag, the image tag and the chart version are the same. The
[chart versioning rules](https://github.com/OmniTrustILM/.github/blob/main/CONTRIBUTING.md#helm-chart-versioning)
apply.

1. Open a pull request from a branch whose name starts with `release`, such as `release/1.5.0`. The chart test accepts a
   release version only there. Set these to `1.5.0`:
   - `version` and `appVersion` in `deploy/charts/auth-opa-policies/Chart.yaml`
   - `image.tag` in `deploy/charts/auth-opa-policies/values.yaml`
   - the default value of `image.tag` in `deploy/charts/auth-opa-policies/README.md`
2. After the merge, push the tag `1.5.0` on the merge commit. The tag publishes the image and the chart in
   separate runs. Check that both pass: the chart is published even when the image build fails.
3. Publish a GitHub release for the tag.

To release a change of the chart alone after `1.5.0`, set only `version` in `Chart.yaml` to `1.5.0-1` in the same kind of
pull request, and push the tag `1.5.0-1`. This tag also builds the image `1.5.0-1` from the tagged commit and moves the
image tag `latest` to it, so check that `main` has no unreleased change of the policies or the `Dockerfile`. The chart
still deploys the image `1.5.0`.

The first change of the chart after a release sets the next `-develop` version, such as `1.6.0-develop`, or
`1.5.0-1-develop` for a change of the chart alone.
