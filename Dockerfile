FROM nvidia/cuda:13.5.0-devel-ubuntu26.04
ARG OPENCV_VERSION=5.0.0
ARG WORKDIR="/workdir"
ARG OPENCV_SRCDIR=$WORKDIR/src/opencv
ARG OPENCV_CONTRIB_SRCDIR=$WORKDIR/src/opencv_contrib
ARG OPENCV_BUILDDIR=$WORKDIR/build/opencv
ARG OPENCV_CONTRIB_BUILDDIR=$WORKDIR/build/opencv_contrib
ARG OPENCV_INSTALLPREFIX="/usr/local/opencv5"
ARG NVIDIA_ARCHES
WORKDIR $WORKDIR
RUN apt update && \
  apt install -y build-essential cmake git pkg-config unzip yasm \
    checkinstall libopenexr-dev libeigen3-dev libcudnn9-dev-cuda-13 \
    libjpeg-dev libpng-dev libtiff-dev libwebp-dev libtesseract-dev \
    libavcodec-dev libavformat-dev libswscale-dev libv4l-dev libva-dev \
    libxvidcore-dev libx264-dev libgtk-3-dev libtbb-dev libavif-dev \
    libopenblas-dev liblapack-dev gfortran python3-dev python3-venv \
    libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev \
    libgstreamer-plugins-bad1.0-dev python3-numpy
RUN mkdir -p "$OPENCV_SRCDIR" "$OPENCV_BUILDDIR" "$OPENCV_CONTRIB_SRCDIR" "$OPENCV_CONTRIB_BUILDDIR"
RUN git clone --branch "$OPENCV_VERSION" --depth 1 \
  https://github.com/opencv/opencv.git "$OPENCV_SRCDIR"
RUN git clone --branch "$OPENCV_VERSION" --depth 1 \
  https://github.com/opencv/opencv_contrib.git "$OPENCV_CONTRIB_SRCDIR"
RUN echo "Supported GPU architecture(s): $NVIDIA_ARCHES" \
    && \
    cmake \
      -S "$OPENCV_SRCDIR" \
      -B "$OPENCV_BUILDDIR" \
      -D ENABLE_CONFIG_VERIFICATION=ON \
      -D CMAKE_BUILD_TYPE=RELEASE \
      -D CMAKE_INSTALL_PREFIX="$OPENCV_INSTALLPREFIX" \
      -D OPENCV_EXTRA_MODULES_PATH=$OPENCV_CONTRIB_SRCDIR/modules \
      -D WITH_CUDA=ON \
      -D WITH_CUDNN=ON \
      -D ENABLE_CUDA_FIRST_CLASS_LANGUAGE=ON \
      -D OPENCV_DNN_CUDA=ON \
      -D ENABLE_FAST_MATH=ON \
      -D CUDA_FAST_MATH=ON \
      -D WITH_CUBLAS=ON \
      -D CUDA_ARCH_BIN=$NVIDIA_ARCHES \
      -D WITH_1394=OFF \
      -D WITH_GSTREAMER=ON \
      -D WITH_V4L=ON \
      -D WITH_TBB=ON \
      -D WITH_LAPACK=ON \
      -D BUILD_opencv_python3=ON \
      -D PYTHON3_EXECUTABLE=$(which python3) \
      -D WITH_WAYLAND=OFF \
      -D WITH_GTK=OFF \
      -D WITH_QT=OFF \
      -D WITH_VTK=OFF \
      -D WITH_JASPER=OFF \
      -D WITH_OPENEXR=ON \
      -D WITH_TESSERACT=ON \
      -D WITH_OPENCLAMDFFT=OFF \
      -D WITH_OPENCLAMDBLAS=OFF \
      -D WITH_NVCUVID=OFF \
      -D WITH_NVCUVENC=OFF \
      -D BUILD_EXAMPLES=OFF \
      -D BUILD_TESTS=OFF \
      -D BUILD_PERF_TESTS=OFF
RUN cmake --build "$OPENCV_BUILDDIR" --parallel $(nproc)
RUN cmake --install "$OPENCV_BUILDDIR"
