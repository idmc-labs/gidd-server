#!/bin/bash -x

export PYTHONUNBUFFERED=1
BASE_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
ROOT_DIR=$(dirname "$BASE_DIR")


if [ "$CI" == "true" ]; then
    set -e
    # Wait until database is ready
    ./manage.py wait_for_resources --db

    # NOTE: do not add a `manage.py test <dummy>` call here. The migration dummy test is its
    # own CI step and runs with --keepdb, so a second run without that flag finds the test
    # database already present and blocks on an interactive prompt. --reuse-db reuses it.
    COVERAGE_FILE=`pwd`/.coverage PYTHONPATH=`pwd` coverage run -m pytest -ra -v --reuse-db --durations=10

    # Collect/Generate reports
    coverage report -i
    coverage html -i
    coverage xml

    mkdir -p $ROOT_DIR/coverage/
    mv htmlcov $ROOT_DIR/coverage/
    mv coverage.xml $ROOT_DIR/coverage/

    set +e
else
    py.test
fi
