#!/usr/bin/env bash
set -e
# The entrypoint inherited from the ROS image sources the Jazzy underlay.
source /ros2_ws/install/local_setup.bash

install -d -m 0755 /run/sshd
ssh-keygen -A
/usr/sbin/sshd -D -o PermitRootLogin=yes

# exec ros2 launch ynx_bringup bringup.launch.py \
#   "ns:=${ROBOT_NS:-nex10}" \
#   "model:=${ROBOT_MODEL:-nex10}" \
#   "ip:=${RCS_HOST:-RobotControlService}" \
#   "port:=${RCS_PORT:-50300}" \
#   "use_mock_hardware:=${USE_MOCK_HARDWARE:-false}" \
#   "use_ft_sensor:=${USE_FT_SENSOR:-true}" \
#   "ft_sensor_ip:=${FT_SENSOR_IP:-192.168.19.210}" \
#   launch_rviz:=false
