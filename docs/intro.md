# Introduction

This project aims at automating the deployment and provision of Docker Swarm
clusters used to deploy students' projects at Chas Academy.

Each cluster deployed comes with [Portainer](https://www.portainer.io), to ease
the deployment and management of stacks on the Swarm cluster without needing to
give everyone ssh access to the underlying infrastructure.

## Use cases

Right now Chas Swarms are used as:

- labb environment for the DOE program
- deployment plattform for Chas Challenge

The plan for the future is to develop this into a standard platform used as a
lab environment for all programs, where to deploy projects developed under the
education at Chas Academy — as well as a platform where each student can deploy
their portfolio projects.

## Traefik

Chas Swarm clusters use an instance of [Traefik
Proxy](https://traefik.io/traefik/) deployed on the cluster to handle all
incoming traffic, and redirect each request to the right service. Traefik takes
care of generating and renewing TLS certificates with *Let's Encrypt*.
