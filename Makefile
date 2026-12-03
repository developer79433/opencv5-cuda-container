IMAGE_NAME=opencv5-cuda
IMAGE_TAG=0.1
IMAGE_FULLNAME=$(IMAGE_NAME):$(IMAGE_TAG)
NVIDIA_BASE_IMAGE=nvidia/cuda:13.5.0-base-ubuntu26.04
QUERY_GPU_ARCH_CMD=nvidia-smi --query-gpu=compute_cap --format=csv,noheader

.PHONY: all
all: build test

.PHONY: build
build:
	if test -z $$NVIDIA_ARCHES ; then \
		if command -v nvidia-smi >/dev/null 2>&1 ; then \
			NVIDIA_ARCHES=`$(QUERY_GPU_ARCH_CMD)` ; \
		else \
			NVIDIA_ARCHES=`docker run --rm --runtime=nvidia --gpus all $(NVIDIA_BASE_IMAGE) $(QUERY_GPU_ARCH_CMD)` ; \
		fi ; \
	fi ; \
	test -n "$$NVIDIA_ARCHES" && \
	echo "Supported GPU architecture(s): $$NVIDIA_ARCHES" && \
	docker build --build-arg NVIDIA_ARCHES=$$NVIDIA_ARCHES -t $(IMAGE_FULLNAME) .

.PHONY: test
test:
	docker run --rm --runtime=nvidia --gpus all $(IMAGE_FULLNAME) bash -c "source /workdir/build/opencv/setup_vars.sh && python3 -c \"import cv2; print('Version:', cv2.__version__); print('CUDA Devices:', cv2.cuda.getCudaEnabledDeviceCount())\""
