#!/bin/bash

# NOTE: migrate and collectstatic are not run here on purpose - they are release-time
# steps owned by the deployment pipeline, and running them from every replica races.
gunicorn config.wsgi:application --timeout=40 --bind 0.0.0.0:7000
