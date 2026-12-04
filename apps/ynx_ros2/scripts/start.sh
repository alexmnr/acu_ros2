#!/usr/bin/env bash
set -e
# The entrypoint inherited from the ROS image sources the Jazzy underlay.
source /ros2_ws/install/local_setup.bash

install -d -m 0755 /run/sshd
ssh-keygen -A

service_pids=()
stop_services() {
    if ((${#service_pids[@]})); then
        kill -TERM "${service_pids[@]}" 2>/dev/null || true
        wait "${service_pids[@]}" || true
    fi
}
trap stop_services EXIT
trap 'exit 0' TERM INT

(
    cd /ros2_ws/src/rgt_desk/rgt_desk_backend
    exec /opt/ynx-desk-venv/bin/python -m uvicorn main:app \
        --host 127.0.0.1 --port 8000 --workers 1
) &
service_pids+=("$!")

/usr/sbin/nginx -g 'daemon off;' &
service_pids+=("$!")

/usr/sbin/sshd -D -e -o PermitRootLogin=yes &
service_pids+=("$!")

status=0
wait -n || status=$?
printf 'A YNX ACU service exited (status %s).\n' "$status" >&2
exit "$((status == 0 ? 1 : status))"
