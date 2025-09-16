FROM ubuntu:24.04 as nv_ub_base

# Update the package list and install Python 3 and pip
RUN apt-get update && \
    apt-get install -y python3 python3-pip wget curl && \
    apt-get -y dist-upgrade
# Set the working directory (optional, but good practice)
WORKDIR /app

RUN wget https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/x86_64/cuda-keyring_1.1-1_all.deb && dpkg -i ./cuda-keyring_1.1-1_all.deb
RUN apt-get update && apt-get -y install cuda-toolkit cuda-libraries-12-6 cuda-libraries-dev-12-6 cuda-toolkit-12-6 cuda-tools-12-6

FROM nv_ub_base as nv_ub_py3.13
WORKDIR /app
COPY requirements.txt requirements.txt
RUN pip install --disable-pip-version-check --root-user-action=ignore --extra-index-url=https://pypi.nvidia.com --break-system-packages -r requirements.txt

FROM nv_ub_py3.13 as nv_ub_scilib_py3.13
WORKDIR /app
COPY data_req.txt data_req.txt
RUN pip install --disable-pip-version-check --root-user-action=ignore --extra-index-url=https://pypi.nvidia.com --break-system-packages -r data_req.txt


FROM nv_ub_scilib_py3.13 as nv_ub_pytorch_py3.13
WORKDIR /app
COPY pytorch_req.txt pytorch_req.txt
RUN pip install --disable-pip-version-check --root-user-action=ignore --extra-index-url=https://download.pytorch.org/whl/cu126 --break-system-packages -r pytorch_req.txt

