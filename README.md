# SPCS lab engines

Generic container images for Snowflake hands-on labs that run in Snowpark Container Services.
The images hold tools only. Each lab mounts its own content (notebooks, data descriptions) from a stage,
so one image serves many labs.

| Image | What's in it |
|---|---|
| `ghcr.io/sfc-gh-boconnor/lab-notebook` | JupyterLab 4 with Python (PySpark 3.5, PyIceberg, pandas, matplotlib) and R (sparklyr, dplyr, ggplot2, httr2) kernels, the Iceberg Spark runtime in `/opt/jars`, autosave off |

Images are public, so a lab install can copy them into a Snowflake image repository with `crane copy`, with no token needed.

## How a lab uses an image

1. Copy the image into the lab account's image repository (from a laptop, or from a job service inside Snowflake).
2. Fill a stage with the lab's notebooks, for example from the lab's Git repository object.
3. Create a service that mounts the stage at `/lab/content` and starts JupyterLab with `--ServerApp.root_dir=/lab/content/notebooks`.

## Builds

GitHub Actions builds each image for `linux/amd64` when its folder changes, pushes it to GHCR and scans it with grype.
Tag `lab-notebook-v1` (and so on) to publish a fixed version.
