FROM osrf/ros:jazzy-desktop

# Arguments for user setup
ARG USERNAME=ubuntu
ARG USER_UID=1000
ARG USER_GID=$USER_UID

# Add user if not exists
RUN if ! id -u $USER_UID >/dev/null 2>&1; then \
        groupadd --gid $USER_GID $USERNAME && \
        useradd -s /bin/bash --uid $USER_UID --gid $USER_GID -m $USERNAME; \
    fi

# Add sudo support
RUN apt-get update && \
    apt-get install -y sudo && \
    echo "$USERNAME ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/$USERNAME && \
    chmod 0440 /etc/sudoers.d/$USERNAME

# Switch to non-root
USER $USERNAME
WORKDIR /home/$USERNAME

# Add user to video group (for Gazebo rendering)
RUN sudo usermod --append --groups video $USERNAME

# Update system and install base tools
RUN sudo apt update && sudo apt upgrade -y && \
    sudo apt install -y \
    git curl build-essential cmake python3-pip \
    python3-colcon-common-extensions python3-rosdep lsb-release gnupg wget \
    python3-opencv python3-pil python3-numpy python3-yaml

# Add OSRF Gazebo repo (Harmonic)
RUN wget https://packages.osrfoundation.org/gazebo.gpg -O - | sudo apt-key add - && \
    echo "deb http://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/gazebo-stable.list && \
    sudo apt update

# Install ROS2 dependencies and Gazebo packages
RUN sudo apt install -y \
    ros-jazzy-turtlebot3* \
    ros-jazzy-slam-toolbox \
    ros-jazzy-nav2-* \
    ros-jazzy-foxglove-bridge \
    ros-jazzy-ros-gz \
    gz-harmonic \
    libgz-sim8-dev libgz-gui8-dev libgz-msgs10-dev libgz-transport13-dev

# Setup rosdep
RUN sudo rosdep init || true && rosdep update

# Setup ROS environment variables and TurtleBot3 model
RUN echo "export TURTLEBOT3_MODEL=burger" >> ~/.bashrc && \
    echo "source /opt/ros/${ROS_DISTRO}/setup.bash" >> ~/.bashrc && \
    echo "if [ -f /dev_final/install/setup.bash ]; then source /dev_final/install/setup.bash; fi" >> ~/.bashrc

# Set working directory for your workspace
WORKDIR /dev_final