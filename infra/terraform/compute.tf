data "oci_core_images" "ol_images" {
  compartment_id           = var.compartment_ocid
  operating_system         = var.os_name
  operating_system_version = var.os_version

  filter {
    name   = "state"
    values = ["AVAILABLE"]
  }
}

locals {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name

  user_data = base64encode(templatefile("${path.module}/../cloud-init/bootstrap.sh", {
    git_repo_url = var.git_repo_url
    git_branch   = var.git_branch
    llm_model_id = var.llm_model_id
  }))
}

resource "oci_core_instance" "vm" {
  compartment_id      = var.compartment_ocid
  availability_domain = local.availability_domain
  display_name        = "${var.project_name}-vm"
  shape               = var.instance_shape

  dynamic "shape_config" {
    for_each = can(regex("Flex$", var.instance_shape)) ? [1] : []
    content {
      ocpus         = var.ocpus
      memory_in_gbs = var.memory_in_gbs
    }
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ol_images.images[0].id
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.public_subnet.id
    assign_public_ip = true
    nsg_ids          = [oci_core_network_security_group.nsg.id]
  }

  metadata = {
    ssh_authorized_keys = var.ssh_public_key
    user_data           = local.user_data
  }
}
