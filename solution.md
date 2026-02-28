# SunPy Docker Assessment - Solution Documentation

## Assessment Information
- **Repository**: SunPy
- **Commit**: `a1a081a` (PR #7911)
- **Base Image**: `python:3.12-slim`
- **Test Command**: `pytest sunpy/time/tests/test_time.py`

## Step-by-Step Implementation Process
1. Initial Setup

I started by creating a new directory for the assessment and creating the Dockerfile:
bash

mkdir sunpy-docker-assessment
cd sunpy-docker-assessment
touch Dockerfile

2. Base Image Selection

Command: FROM python:3.12-slim

    Reason: This was explicitly required by the assessment

    Benefits: Slim variant reduces final image size while providing Python 3.12

3. System Dependencies Installation

Command:
dockerfile

RUN apt-get update && apt-get install -y \
    git \
    gcc \
    g++ \
    && rm -rf /var/lib/apt/lists/*

Why these packages?

    git: Necessary for cloning the SunPy repository

    gcc and g++: Required for compiling Python packages with C extensions (numpy, scipy, etc.)

    Cleanup command: Removes apt cache to keep image size small

4. Repository Cloning

Commands:
dockerfile

WORKDIR /app
RUN git clone https://github.com/sunpy/sunpy.git && \
    cd sunpy && \
    git checkout a1a081a

Purpose: Clones the exact version specified in the assessment (PR #7911 at commit a1a081a)
5. Python Dependencies Installation

Commands:
dockerfile

WORKDIR /app/sunpy
RUN pip install --no-cache-dir --upgrade pip
RUN pip install --no-cache-dir \
    numpy \
    scipy \
    astropy \
    pandas \
    matplotlib
RUN pip install --no-cache-dir -e .[tests]

Why each part:

    --no-cache-dir: Prevents pip from caching packages, reducing image size

    --upgrade pip: Ensures latest pip version for better dependency resolution

    Scientific packages: Core dependencies required by SunPy

    .[tests]: Installs all test dependencies including pytest plugins

    -e: Editable mode ensures we're testing the source code, not a pre-compiled version

## Challenges Faced and Solutions
Challenge 1: Long Build Time (>7 minutes)

Initial Build Time: 449.4 seconds (~7.5 minutes)

Solution Implemented:

    Separated dependency installation into layers for better caching

    Used specific compilers (gcc, g++) instead of the heavier build-essential package

    Subsequent builds are faster due to Docker layer caching

Challenge 2: Missing Pytest Plugins

Error Encountered:
text

pytest: error: unrecognized arguments: --doctest-rst --dist --arraydiff

Debugging Process:

    Examined the pytest.ini file to see configuration:
    bash

    docker run --rm -it sunpy-test cat /app/sunpy/pytest.ini

    Identified required plugins:

        --doctest-rst → needs pytest-doctestplus

        --dist → needs pytest-xdist

        --arraydiff → needs pytest-arraydiff

Solution: Used .[tests] extra which automatically installs all required testing dependencies
Challenge 3: Missing pandas Dependency

Error Encountered:
text

ModuleNotFoundError: No module named 'pandas'

Debugging Process:

    The error appeared when trying to import the test module

    pandas is commonly used for time series handling in scientific Python

Solution: Added pandas to the explicit dependency installation list
Challenge 4: Unknown Pytest Config Warnings

Warnings:
text

PytestConfigWarning: Unknown config option: asdf_schema_root
PytestConfigWarning: Unknown config option: asdf_schema_tests_enabled

Analysis:

    These are ASDF (Advanced Scientific Data Format) related configurations

    They don't affect the time module tests

    Decision: Ignored as they're warnings, not errors, and tests still pass

## Testing and Verification
Build Process
bash

docker build -t sunpy-test .

Build Output: Successfully built image sunpy-test:latest
Test Execution
bash

docker run --rm sunpy-test pytest sunpy/time/tests/test_time.py -v

Test Results
text

============================= test session starts ==============================
platform linux -- Python 3.12.12, pytest-9.0.2, pluggy-1.6.0
rootdir: /app/sunpy
configfile: pytest.ini
plugins: doctestplus-1.7.1, xdist-3.8.0, arraydiff-0.6.1, ...
collected 50 items

sunpy/time/tests/test_time.py::test_parse_time_24 PASSED
sunpy/time/tests/test_time.py::test_parse_time_24_2 PASSED
sunpy/time/tests/test_time.py::test_parse_time_microseconds_excess_trailing_zeros PASSED
... (all 50 tests passed)

========================================================================== 
50 passed, 2 warnings in 1.13s

Lessons I learned
1. Docker Layer Optimization

    Order commands from least to most frequently changing
    Group related commands to minimize layers
    Clean up package manager caches to reduce image size

2. Python Dependency Management

    Using extras like .[tests] is more reliable than manually listing test plugins
    Scientific Python packages often need compilers (gcc/g++)
    Always check the pytest.ini for required plugins

3. Debugging Strategy

    Use docker run --rm -it <image> <command> to inspect the container
    Check configuration files (pytest.ini) to understand requirements
    Run tests with -v flag for verbose output
    Don't let warnings stop progress if tests pass

4. Time Optimization

    First build is always slower due to downloading/compiling
    Layer caching makes subsequent builds faster
    Consider using --no-cache-dir to save space, not time