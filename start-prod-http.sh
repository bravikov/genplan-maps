#!/bin/bash -e

source .prod_env
rm -rf staticfiles
python manage.py collectstatic
gunicorn -b '0.0.0.0:8000' system.wsgi
