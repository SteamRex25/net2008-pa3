terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

resource "docker_network" "pa3_net" {
  name = "pa3-net"
}

resource "docker_volume" "pa3_out" {
  name = "pa3-out"
}

resource "docker_container" "pa3_app" {
  name  = "pa3-app"
  image = "net2008-pa3:1.0"

  must_run = false

  entrypoint = ["python", "logsum.py"]
  command    = ["/data/access.log", "/out"]

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  networks_advanced {
    name = docker_network.pa3_net.name
  }
  # because I just had to make it dynamic for some reason -_-
  volumes {
    host_path      = abspath("${path.module}/../data")
    container_path = "/data"
    read_only      = true
  }

  volumes {
    volume_name    = docker_volume.pa3_out.name
    container_path = "/out"
  }

  depends_on = [docker_volume.pa3_out]
}

resource "docker_container" "pa3_report" {
  name  = "pa3-report"
  # needed this image so I could actually configure ngix
  image = "debian:bookworm-slim"
  # had to make sure it stayed on somehow right?
  command = ["sleep", "infinity"]

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  networks_advanced {
    name = docker_network.pa3_net.name
  }

  ports {
    internal = 80
    external = var.report_port
  }
  # just here so the program doesn't output weird
  volumes {
    volume_name    = docker_volume.pa3_out.name
    container_path = "/out"
  }

  depends_on = [docker_volume.pa3_out]
}
