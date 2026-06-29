# 1.VPC
resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name="${var.client_name}_vpc1"
    Managed_by = "${var.managed_by}"
  }
}
# 2.public IGW
resource "aws_internet_gateway" "my_igw" {
  vpc_id = aws_vpc.my_vpc.id

  tags = {
    Name="${var.client_name}_igw1"
    Managed_by = "${var.managed_by}"
  }
  
}
# 3. public subnet
resource "aws_subnet" "my_pub_subnet" {
  vpc_id     = aws_vpc.my_vpc.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "${var.client_name}_pub_subnet1"
    Managed_by = "${var.managed_by}"
  }
}
# 4. private subnet
resource "aws_subnet" "my_pri_subnet" {
  vpc_id     = aws_vpc.my_vpc.id
  cidr_block = "10.0.2.0/24"

  tags = {
    Name = "${var.client_name}_pri_subnet1"
    Managed_by = "${var.managed_by}"
  }
}
resource "aws_subnet" "my_pri_subnet2" {
  vpc_id            = aws_vpc.my_vpc.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "ap-south-1b"

  tags = {
    Name = "${var.client_name}_pri_subnet2"
  }
}
# 5. public route table
resource "aws_route_table" "my_pub_route_table" {
  vpc_id = aws_vpc.my_vpc.id

  # since this is exactly the route AWS will create, the route will be adopted
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my_igw.id
  }
  tags = {
    Name="${var.client_name}_pub_rt"
    managed_by = "${var.managed_by}"
  }
}
# 6. private route table
resource "aws_route_table" "my_pri_route_table" {
  vpc_id = aws_vpc.my_vpc.id
  
  tags = {
    Name="${var.client_name}_pri_rt"
    managed_by = "${var.managed_by}"
  } 
}

# 7. public subnet association
resource "aws_route_table_association" "my_pub_subnet_association" {
  subnet_id      = aws_subnet.my_pub_subnet.id
  route_table_id = aws_route_table.my_pub_route_table.id
}
# 8. private subnet association
resource "aws_route_table_association" "my_pri_subnet_association" {
  subnet_id      = aws_subnet.my_pri_subnet.id
  route_table_id = aws_route_table.my_pri_route_table.id
}

# 9.security group
resource "aws_security_group" "my_sg" {
  name        = "${var.client_name}_sg"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.my_vpc.id

    ingress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["152.57.82.200/32",aws_vpc.my_vpc.cidr_block]
  }
   ingress {
    from_port        = 3306
    to_port          = 3306
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
  }
  ingress {
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"]
  }
   egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "${var.client_name}_sg"
    managed_by = "${var.managed_by}"
  }
 
}
# 10.ec2 instance
resource "aws_instance" "my_ec2" {
  ami           = "ami-0b5e42d6aca433b50"
  instance_type = "t3.micro"
  subnet_id = aws_subnet.my_pub_subnet.id
  key_name = "client_key_pair"
  associate_public_ip_address = "true"
  vpc_security_group_ids = [aws_security_group.my_sg.id]

  tags = {
    Name = "${var.client_name}_ec2"
    managed_by= "${var.managed_by}"
  }
}

#11.db subnet
resource "aws_db_subnet_group" "my_db_subnet_group" {
  name       = "${var.client_name}_db_subnet_group"
  subnet_ids = [aws_subnet.my_pri_subnet.id,aws_subnet.my_pri_subnet2.id]

  tags = {
    Name = "${var.client_name}_db_subnet_group"
    managed_by= "${var.managed_by}"
  }
}

# 11.rds instance
resource "aws_db_instance" "my_db" {
  allocated_storage    = 10
  db_name              = "terra_db"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "foo"
  password             = "foobarbaz"
  parameter_group_name = "default.mysql8.0"
  port = 3306
  vpc_security_group_ids = [aws_security_group.my_sg.id]
  db_subnet_group_name = aws_db_subnet_group.my_db_subnet_group.name
  skip_final_snapshot = true
  multi_az = false
  tags = {
    Name = "${var.client_name}_my_db"
    managed_by= "${var.managed_by}"
  }
}


#output
output "ec2_public_ip" {
  description = "ec2 public ip"
  value = aws_instance.my_ec2.public_ip
}

output "rds_endpoint" {
  description = "rds_endpoint"
  value = aws_db_instance.my_db.endpoint
}
