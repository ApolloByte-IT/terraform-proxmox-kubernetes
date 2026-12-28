<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.15.8 |
| <a name="requirement_macaddress"></a> [macaddress](#requirement\_macaddress) | 0.3.2 |
| <a name="requirement_proxmox"></a> [proxmox](#requirement\_proxmox) | 0.111.1 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_macaddress"></a> [macaddress](#provider\_macaddress) | 0.3.2 |
| <a name="provider_proxmox"></a> [proxmox](#provider\_proxmox) | 0.111.1 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [macaddress_macaddress.this](https://registry.terraform.io/providers/ivoronin/macaddress/0.3.2/docs/resources/macaddress) | resource |
| [proxmox_virtual_environment_vm.qemu_vm](https://registry.terraform.io/providers/bpg/proxmox/0.111.1/docs/resources/virtual_environment_vm) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_bios_type"></a> [bios\_type](#input\_bios\_type) | BIOS to give the Proxmox VM. | `string` | n/a | yes |
| <a name="input_bridge"></a> [bridge](#input\_bridge) | Name of the bridge to connect the VM to | `string` | n/a | yes |
| <a name="input_cpu_cores"></a> [cpu\_cores](#input\_cpu\_cores) | CPU cores to give the Proxmox VM. | `number` | n/a | yes |
| <a name="input_cpu_sockets"></a> [cpu\_sockets](#input\_cpu\_sockets) | CPU sockets to give the Proxmox VM. | `number` | n/a | yes |
| <a name="input_cpu_type"></a> [cpu\_type](#input\_cpu\_type) | cpu type of the VM | `string` | n/a | yes |
| <a name="input_disk_datastore"></a> [disk\_datastore](#input\_disk\_datastore) | The Proxmox storage pool where VM disk will be stored on. | `string` | n/a | yes |
| <a name="input_disk_interface"></a> [disk\_interface](#input\_disk\_interface) | The interface name of the VM disk. | `string` | n/a | yes |
| <a name="input_disk_size_gb"></a> [disk\_size\_gb](#input\_disk\_size\_gb) | Disk size in GB of VM. | `number` | n/a | yes |
| <a name="input_interface_model"></a> [interface\_model](#input\_interface\_model) | Interface model for the network interface | `string` | n/a | yes |
| <a name="input_iso"></a> [iso](#input\_iso) | The ISO file located in a Proxmox ISO datastore to use for the VM. | `string` | n/a | yes |
| <a name="input_keyboard_layout"></a> [keyboard\_layout](#input\_keyboard\_layout) | Keyboard layout for the VM | `string` | n/a | yes |
| <a name="input_mac_address"></a> [mac\_address](#input\_mac\_address) | Optional: Manual MAC address to assign to the VM. | `string` | `null` | no |
| <a name="input_memory_gb"></a> [memory\_gb](#input\_memory\_gb) | Memory in MB to give the Proxmox VM. | `number` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the Proxmox VM. | `string` | n/a | yes |
| <a name="input_node_type"></a> [node\_type](#input\_node\_type) | Controller or Worker | `string` | n/a | yes |
| <a name="input_proxmox_pool_name"></a> [proxmox\_pool\_name](#input\_proxmox\_pool\_name) | The name for the Proxmox QEMU VM pool that the VM will be a member of. | `string` | n/a | yes |
| <a name="input_static_ipv4"></a> [static\_ipv4](#input\_static\_ipv4) | Static IPv4 to apply Proxmox VM. This is not used directly in the module, but as a way to pass the desired static IPv4 back to the calling module for configuration | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tag to give the Proxmox VM. | `list(string)` | n/a | yes |
| <a name="input_talos_machine_config_file_path"></a> [talos\_machine\_config\_file\_path](#input\_talos\_machine\_config\_file\_path) | Path to the talos machine configuration file for this node. | `string` | n/a | yes |
| <a name="input_target_node"></a> [target\_node](#input\_target\_node) | The node to deploy the Proxmox VM onto. | `string` | n/a | yes |
| <a name="input_tpm_enabled"></a> [tpm\_enabled](#input\_tpm\_enabled) | Enable TPM support | `bool` | n/a | yes |
| <a name="input_vm_id"></a> [vm\_id](#input\_vm\_id) | ID of the Proxmox VM. | `number` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_current_node"></a> [current\_node](#output\_current\_node) | n/a |
| <a name="output_disk_size"></a> [disk\_size](#output\_disk\_size) | Disk size of the VM |
| <a name="output_id"></a> [id](#output\_id) | n/a |
| <a name="output_ipv4"></a> [ipv4](#output\_ipv4) | n/a |
| <a name="output_mac_address"></a> [mac\_address](#output\_mac\_address) | n/a |
| <a name="output_name"></a> [name](#output\_name) | n/a |
| <a name="output_node_type"></a> [node\_type](#output\_node\_type) | Cluster role type. |
| <a name="output_static_ipv4"></a> [static\_ipv4](#output\_static\_ipv4) | n/a |
| <a name="output_talos_machine_config_file_path"></a> [talos\_machine\_config\_file\_path](#output\_talos\_machine\_config\_file\_path) | Path to the talos machine configuration file for this node. |
<!-- END_TF_DOCS -->