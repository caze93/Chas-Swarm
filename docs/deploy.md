# Deploying a new cluster

To deploy a new cluster you will need access to [this
repository](https://gitlab.com/chas-academy3/swarm).

The process of deploying a new cluster (or re-deploying an existing one) is
almost completely automated (see the [roadmap](./todo.md) for more informations
on what's left to do).

## Overview

1. (if creating a new environment) add a target to `terraform/targets` as a yaml
   file
2. trigger a new pipeline on the `master` branch
3. this will generate a dynamic CI file, and:
    1. generate custom `.tf` files from a template
    2. lint the generated files
    3. initialize a shared terraform state hosted on GitLab (each target has its
       own independent tf state)
    4. run `terraform plan` for each target
4. at this point you will manually trigger a job running `terraform destroy` (if
   decommissioning an existing environment) or `terraform apply` (if
   [re]creating an environment). **NB**: pay attention not to trigger the
   `destroy` jobs by mistake as the whole environment will be decommissioned.
5. if your ran `apply` above, that will trigger a CI job that generates a custom
   Ansible inventory from a template
6. run a CI job to apply an Ansible playbook to the dynamically generated
   inventory. This playbook takes care of installing Docker, setting up a new
   Swarm cluster, deploying Portainer + Portainer Agent as a stack; as well as
   mounting an NFS share on all nodes of the cluster.
7. Last, a CI job will run to deploy Traefik to the swarm cluster
8. One last, manual, step is required to make the portainer webGUI accessible
   via traefik

## Decommissioning an existing cluster

Sometimes you might want to completely delete an existing cluster. This can be
done to decommission an environment that's no longer in use, or as an initial
step before re-deploying the whole thing (in case something's broken beyond
repair, it might be quicker to simply delete and re-deploy the whole
environment).

Here are the needed steps

### Trigger a new pipeline

Trigger a new pipeline on the `master` branch. This will dynamically generate
and include a downstream pipeline.

![Trigger main pipeline](./trigger-main-pipeline.png)

Let the downstream pipeline run the first jobs automatically (`lint-*`,
`init-state-*` and `plan-*`). In the downstream pipeline there will be one
"track" for each active target (or environment). This may be best shown using
the "Job dependencies" view in GitLab with the "show dependencies" toggled on).

![Downstream pipeline](./downstream-pipeline.png)

Once the `plan-*` jobs are done, you can manually trigger a `destroy-*` job
**ONLY FOR YOUR SPECIFIC ENVIRONMENT**. I cannot stress this enough: **CLICKING
THE WRONG BUTTON HERE WILL HAVE ANNOYING CONSEQUENCES**. Think before you click.
Then think again. Then double-check with your closest colleague that you aren't
clicking on the wrong one. Then think again. Only then you can click.

![Apply and destroy jobs](./apply-and-destroy-jobs.png)

Once your destroy job is done, the whole environment is deleted, all the infra
is removed from Hetzner, all DNS records are purged.

### Edit or delete the target file

If you are decommissioning the environment, delete its target file under
`terraform/targets`, or just edit the file and set the `active` key to `false`
to avoid having the target included in the generated CI job.


## Deploying a target

Deploying a target can be done either for a completely new target, or when
re-deploying an existing target that was recently deleted with the instructions
above.

### When creating a completely new cluster

You will need to add a `.yaml` file to `terraform/targets`. The yaml file should
have the following structure:

```yaml
# Here is an example definition of targets with comments explaining every field.
#
# Copy this file to define a new target.

# Is the target active? If not, CI will not create a CI job to deploy the
# target.
active: true

# The name of the target. This will be used to create unique names for resources
# on Hetzner. NB: This should be the same name as the .yaml file for the target,
otherwise the CI won't work correctly!
name: your-target-name

# The base domain to use. This will be used as a starting point to create DNS
# records ponting directly to the servers.
#
# NB: This *MUST* end with the `.` character!
base_domain: 'your-cluster.swarm.chasacademy.dev.'

# The wildcard domain to assign to the manager node. This will be the base for
# the domain names that users will be allowed to use via Traefik.
#
# NB: Make sure this does not conflict with the base_domain above!
#
# NB: This *MUST* end with the `.` character!
wildcard_domain: '*.your-cluster.chasacademy.dev.'

# The size of the NFS volume at creation. This can be resized later.
nfs_size: 50

```

A few important things:
- if your target name is `your-target-name`, the file containing the target
  needs to be `your-target-name.yaml`. Any other name will make the CI fail!
- the `base_domain` is used to create DNS A records pointing directly to the
  servers
- the `wildcard_domain` creates a wildcard DNS record used by everything behind
  Traefik. make this short and memorable, and make sure this doesn't conflicts
  with `base_domain`
- Make sure your domains end with `.` or Hetzner DNS won't be too happy :(
### Deploying a target

Trigger a new pipeline (if creating a new target, commit the new target file and
push your changes, triggering a new pipeline. Otherwise, trigger one manually).

Let the downstream pipeline run through `lint-*`, `init-*`, and `plan-*`.

![Trigger main pipeline](trigger-main-pipeline.png)

![Downstream pipeline](downstream-pipeline.png)

Once that is done, trigger the `apply-*` CI job **ONLY FOR YOUR TARGET**.

TODO: Continue from here...
