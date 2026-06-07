# Cloudwork CI/CD Files

Copy these files into the root of the GitHub repository that contains:

```text
backend/Dockerfile
frontend/Dockerfile
```

Required GitHub repository secrets:

```text
SWR_USERNAME
SWR_PASSWORD
KUBE_CONFIG
```

The workflow uses:

```text
swr.cn-north-4.myhuaweicloud.com/cloudwork/backend:<git-short-sha>
swr.cn-north-4.myhuaweicloud.com/cloudwork/frontend:<git-short-sha>
```

After the pipeline succeeds, verify in CloudShell:

```bash
bash scripts/verify-cicd.sh default
```

If your Deployment namespace is not `default`, pass the actual namespace:

```bash
bash scripts/verify-cicd.sh your-namespace
```
