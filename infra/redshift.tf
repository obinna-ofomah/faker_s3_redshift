# Pull password from ssm paramater store
data "aws_ssm_parameter" "cluster_password" {
  name = "redshift_cluster_password"
}


# Create a Redshift Cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "obinna-redshift-cluster"
  database_name      = "obinnadb"
  master_username    = "obinna"
  master_password    = data.aws_ssm_parameter.cluster_password.value
  node_type          = "ra3.large"
  cluster_type       = "multi-node"
  multi_az           = true

  number_of_nodes     = 2
  publicly_accessible = true

  vpc_security_group_ids    = [aws_security_group.redshift_sg.id]
  iam_roles                 = [aws_iam_role.redshift_role.arn]
  cluster_subnet_group_name = aws_redshift_subnet_group.subnet_group.name

  skip_final_snapshot = true

  tags = {
    Name        = "Obinna Redshift Cluster"
    Environment = "Development"
  }
}