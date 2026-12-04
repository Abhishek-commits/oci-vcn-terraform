resource "oci_core_vcn" "vcn" {
  compartment_id = var.compartment_id
  cidr_block     = "10.0.0.0/16"
  display_name   = "TFVCN001"
}

resource "oci_core_subnet" "public_subnet" {
  cidr_block     = "10.0.1.0/24"
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "PublicSubnet"
  route_table_id = oci_core_route_table.route_table_internet.id
}

resource "oci_core_subnet" "private_subnet" {
  cidr_block     = "10.0.2.0/24"
  compartment_id = var.compartment_id
  display_name   = "PrivateSubnet"
  vcn_id         = oci_core_vcn.vcn.id
  route_table_id = oci_core_route_table.route_table_nat.id
}

resource "oci_core_route_table" "route_table_internet" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = var.public_route_table_display_name

  route_rules {
    network_entity_id = oci_core_internet_gateway.internet_gateway.id
    description       = "Internet-gateway-rule"
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
  }
}

resource "oci_core_route_table" "route_table_nat" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = var.private_route_table_display_name

  route_rules {
    description       = "nat-gateway-rule"
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_nat_gateway.nat_gateway.id
  }
}

resource "oci_core_internet_gateway" "internet_gateway" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  enabled        = var.internet_gateway_enabled
  display_name   = var.internet_gateway_display_name
}

resource "oci_core_nat_gateway" "nat_gateway" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = var.nat_gateway_display_name
  block_traffic  = false
}
