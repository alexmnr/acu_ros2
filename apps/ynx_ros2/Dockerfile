FROM ros:jazzy-ros-base

ARG DEBIAN_FRONTEND=noninteractive
ENV ROS_DOMAIN_ID=19 \
    RMW_IMPLEMENTATION=rmw_cyclonedds_cpp

SHELL ["/bin/bash", "-c"]
WORKDIR /ros2_ws

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    libabsl-dev \
    libgrpc++-dev \
    libgrpc-dev \
    libprotobuf-dev \
    pkg-config \
    protobuf-compiler \
    protobuf-compiler-grpc \
    python3-colcon-common-extensions \
    python3-rosdep \
    ros-${ROS_DISTRO}-moveit \
    ros-${ROS_DISTRO}-moveit-servo \
    ros-${ROS_DISTRO}-pilz-industrial-motion-planner \
    ros-${ROS_DISTRO}-rmw-cyclonedds-cpp \
    ros-${ROS_DISTRO}-ros2-control \
    ros-${ROS_DISTRO}-ros2-controllers \
    ros-${ROS_DISTRO}-ros2controlcli \
    ros-${ROS_DISTRO}-tf-transformations \
    openssh-server \
    && rm -rf /var/lib/apt/lists/*

# SSH Server Setup
RUN mkdir /var/run/sshd \
    && echo 'root:root' | chpasswd \
    && sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config \
    && sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
EXPOSE 22

COPY repos/ src/

# Build ROS2 workspace
RUN bash -c "source /opt/ros/${ROS_DISTRO}/setup.bash \
    && cd /ros2_ws \
    && colcon build --event-handlers console_cohesion+"

# Automatically source ROS2 and workspace setup files for interactive shells
RUN echo "source /opt/ros/${ROS_DISTRO}/setup.bash" >> /root/.bashrc
RUN echo "source /ros2_ws/install/setup.bash" >> /root/.bashrc
RUN echo "export ROS_DOMAIN_ID=19" >> /root/.bashrc

ENV ROS_DOMAIN_ID=19

CMD ["/usr/sbin/sshd", "-D"]

COPY scripts/start.sh /usr/local/bin/start
RUN chmod 0755 /usr/local/bin/start
CMD ["/usr/local/bin/start"]

# Build and serve YNX Desk from the submodule already copied into /ros2_ws/src.
RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx python3-venv tini tmux \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv --system-site-packages /opt/ynx-desk-venv \
    && /opt/ynx-desk-venv/bin/pip install --no-cache-dir \
        -r /ros2_ws/src/rgt_desk/rgt_desk_backend/requirements.txt

RUN --mount=type=bind,from=node:24-bookworm-slim,source=/usr/local,target=/opt/ynx-desk-node \
    export PATH="/opt/ynx-desk-node/bin:$PATH" \
    && cd /ros2_ws/src/rgt_desk/rgt_desk_frontend \
    && npm ci --cache /tmp/ynx-desk-npm-cache \
    && sed -i '/^const dynamicBaseURL = /c\const dynamicBaseURL = "/api";' src/services/api.js \
    && npm run build \
    && rm -rf node_modules /tmp/ynx-desk-npm-cache

# Allow the ACU environment to override the controller address used by Start.
RUN sed -i 's/ip:=RobotControlService/"ip:=${RCS_HOST:-RobotControlService}" "port:=${RCS_PORT:-50300}"/' \
    /ros2_ws/src/rgt_desk/process_scripts/nex10.sh

COPY scripts/nginx.conf /etc/nginx/nginx.conf
EXPOSE 80
ENTRYPOINT ["/usr/bin/tini", "--", "/ros_entrypoint.sh"]
