FROM python:3.12-slim

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    gcc \
    g++ \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Clone repository
RUN git clone https://github.com/sunpy/sunpy.git && \
    cd sunpy && \
    git checkout a1a081a

WORKDIR /app/sunpy

# Upgrade pip
RUN pip install --no-cache-dir --upgrade pip

# Install core scientific Python packages
RUN pip install --no-cache-dir \
    numpy \
    scipy \
    astropy \
    pandas \
    matplotlib

# Install SunPy with test dependencies
RUN pip install --no-cache-dir -e .[tests]

# Verify installation
RUN python -c "import sunpy; print(f'SunPy version: {sunpy.__version__}')"