# GCP Platform Lab

This repo is a lab intended to serve as a practical study material for GCP.

Tools:

-   [floci-gcp](https://github.com/floci-io/floci-gcp) for emulating all GCP services, and run it locally.
-   [opentofu](https://github.com/opentofu/opentofu) for building all my gcp infrastructure as code.

# Docker image for floci-gcp

I build the image from main branch on floci-gcp repo

```bash
git clone https://github.com/floci-io/floci-gcp.git
cd floci-gcp
docker build -f docker/Dockerfile -t floci-gcp:main .
```
