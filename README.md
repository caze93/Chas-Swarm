# Automated Docker Swarm Platform – School Project (Showcase)
This repository contains my final DevOps Engineer school project, showcasing an 
automated Docker Swarm platform with Portainer and Traefik.

**NB**: Each active target need to have the same value on the `name` key as
their filename (i.e.: target with `.name` "my-cluster" is in a file called
`my-cluster.yaml`).

# Overview
This setup spins up a 3 node swarm cluster, and a storage server.

The storage server exposes an NFS share on the local hetzner network, and each
node automatically mounts it to =/srv/docker/volumes/=.

The idea is to have all bind volumes reside on the NFS share, so containers can
be migrated across nodes without losing data (or having to migrate data
manually).
# IaC + CMT
Terraform and Ansible are used to:
- provision the needed infrastructure and DNS records on hetzner
- configure the machines
  - set up NFS share
  - set up NFS clients
  - install docker on the 3 nodes
# Manual steps
The parts that aren't yet automated:
## initializing the docker swarm cluster
Run the following on =server-1=:
```bash
  docker swarm init --advertise-addr 10.0.1.5
```

you'll get some output in the form:
```bash
  docker swarm join --token <token> 10.0.1.5:2377
```

Run that on =server-2= and =server-3=, they will give the output:
```bash
  This node joined a swarm as a worker.
```
## installing portainer
Deploy the [portainer stack](portainer-agent-stack.yml) on the manager node.

Assuming you copied over the stack to a file named =portainer.yml=:
```bash
  docker stack deploy -c portainer.yml portainer
```

You can now reach portainer on [this link](https://server-1.swarm.chasacademy.dev:9443) (with a self-signed cert).

Set up the admin user, and choose "Get started".
## installing traefik
Create an overlay network called =traefik-public= (enable manual container attachment).

Add the =traefik-public.traefik-public-certificates= label as =true= to the
manager node.

Create a new stack in portainer using the [given traefik stack file](traefik.yml). Make sure to
set the envvars for the stack [according to this guide.](https://dockerswarm.rocks/traefik/#preparation)

Make sure all works by visiting [the traefik dashboard](https://traefik.swrm.chasacademy.dev/dashboard/#/), and logging in using HTTP
basic auth set up earlier.

Now portainer will be available with a TLS cert from Let's Encrypt [here](https://portainer.swrm.chasacademy.dev).
