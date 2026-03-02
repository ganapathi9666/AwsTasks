## CALLING VPC ##

module "vpc" {
  source   = "./vamsi-modules/vpc-module"
  vpc_cidr = "10.0.0.0/16"
  vpc_name = "Vamsi-VPC"
}

## CALLING TWO SUBNETS BECAUSE I WANT CREATE TWO EC2'S IN DIFFERENT SUBNETS ##

module "subnet1" {
  source      = "./vamsi-modules/subnet-module"
  vpc_id      = module.vpc.vamsi_task_vpc
  subnet_cidr = "10.0.1.0/24"
  az          = "ap-south-1a"
  subnet_name = "Vamsi-Subnet-1"
}

module "subnet2" {
  source      = "./vamsi-modules/subnet-module"
  vpc_id      = module.vpc.vamsi_task_vpc
  subnet_cidr = "10.0.2.0/24"
  az          = "ap-south-1b"
  subnet_name = "Vamsi-Subnet-2"
}

## CALLING IGW ##

module "igw" {
  source   = "./vamsi-modules/igw-module"
  vpc_id   = module.vpc.vamsi_task_vpc
  igw_name = "my-vamsi"
}


## CALLING  TWO ROUTE TABLES BECAUSE I HAVE CREATED TWO SUBNETS ##

module "route_table_1" {
  source    = "./vamsi-modules/route-table"
  vpc_id    = module.vpc.vamsi_task_vpc
  igw_id    = module.igw.vamsi_task_igw
  subnet_id = module.subnet1.Vamsi_id
  rt_name   = "rt-subnet-1"
}

module "route_table_2" {
  source    = "./vamsi-modules/route-table"
  vpc_id    = module.vpc.vamsi_task_vpc
  igw_id    = module.igw.vamsi_task_igw
  subnet_id = module.subnet2.Vamsi_id
  rt_name   = "rt-subnet-2"
}

## CALLING SECURITY GROUP ##

module "sg" {
  source       = "./vamsi-modules/sg-module"
  sg_name      = "Aruna-SG"
  vpc_id       = module.vpc.vamsi_task_vpc
  allowed_cidr = ["0.0.0.0/0"]
}



## CALLING EC2'S TWO FOR EVERY INSTANCE I HAVE CREATED TWO SUBNETS ##
## AND HERE WHY I AM CREATING TWO INSTACE FOR ALB I NEED TWO EC2'S ##

module "ec2_1" {
  source        = "./vamsi-modules/ec2-module"
  ami           = "ami-019715e0d74f695be"
  instance_type = "t3.micro"
  subnet_id     = module.subnet1.Vamsi_id
  sg_id         = module.sg.Vamsi_id
  instance_name = "Vamsi-1"
}

module "ec2_2" {
  source        = "./vamsi-modules/ec2-module"
  ami           = "ami-019715e0d74f695be"
  instance_type = "t3.micro"
  subnet_id     = module.subnet2.Vamsi_id
  sg_id         = module.sg.Vamsi_id
  instance_name = "Vamsi-2"
}


### APPLICATION LOAD BALANCER ###

module "alb" {
  source   = "./vamsi-modules/alb-module"
  alb_name = "Aruna-ALB"
  tg_name  = "Aruna-TG"
  vpc_id   = module.vpc.vamsi_task_vpc
  subnet_ids = [
    module.subnet1.Vamsi_id,
    module.subnet2.Vamsi_id
  ]
  sg_id = module.sg.Vamsi_id
  instance_ids = [
    module.ec2_1.Vamsi_id,
    module.ec2_2.Vamsi_id
  ]
}

### DEPLOYING MY TERRAFORM.TFSTATE IN S3 BUCKET AND CREATION OF S3 BUCKET ###


module "Aruna" {
  source      = "./vamsi-modules/s3"
  bucket_name = "vamsi8185820127"
}

terraform {
   backend "s3" {
     bucket = "vamsi8185820127"
     key    = "terraform.tfstate"
     region = "ap-south-1"
   }
 }

