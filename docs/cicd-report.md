# CI/CD Pipeline Report Notes

## Pipeline Result Screenshots

Take screenshots from GitHub Actions showing all stages passed:

- Checkout code
- Login to SWR
- Build backend image
- Build frontend image
- Push backend image
- Push frontend image
- Setup kubectl
- Setup kubeconfig
- Update backend deployment
- Update frontend deployment
- Wait for rollout
- Verify deployment images

Take another screenshot from CloudShell:

```bash
kubectl get deployment backend frontend \
  -o custom-columns=NAME:.metadata.name,IMAGE:.spec.template.spec.containers[*].image
```

The image tag should be a Git commit short SHA, for example:

```text
backend    swr.cn-north-4.myhuaweicloud.com/cloudwork/backend:a1b2c3d
frontend   swr.cn-north-4.myhuaweicloud.com/cloudwork/frontend:a1b2c3d
```

## CI vs CD

CI, or Continuous Integration, means that after code is committed, the platform automatically checks out the source code, builds the application, runs tests if configured, and produces build artifacts such as container images. In this experiment, GitHub Actions automatically builds the backend and frontend Docker images and pushes them to SWR. This belongs to CI.

CD, or Continuous Deployment, means that after the build artifact is ready, the pipeline automatically releases it to the runtime environment. In this experiment, the workflow updates the backend and frontend Kubernetes Deployments in the CCE cluster with the new image tag and waits for the rollout to finish. This belongs to CD.

## GitOps

GitOps uses a Git repository as the single source of truth for the desired system state. Application code, Kubernetes manifests, Helm values, and deployment changes are managed through Git commits and pull requests. Automation tools continuously compare the real cluster state with the desired state in Git and reconcile differences. The main benefits are traceability, rollback, auditability, and fewer manual changes in the cluster.

## Experiment Analysis

The pipeline implements an end-to-end path from code submission to Kubernetes deployment. Each push creates a unique image tag based on the Git commit SHA, so the running version can be traced back to a specific code revision. After the image is pushed to SWR, the pipeline uses `kubectl set image` to update the CCE Deployment template, which triggers a rolling update. Kubernetes then gradually creates new Pods and terminates old Pods, keeping the service available during the update.
