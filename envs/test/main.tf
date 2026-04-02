provider "aws" {
  region = "us-east-2"
}
module "eks_cluster_role" {
  source = "../../modules/iam"

  role_name = "eks-cluster-role-sam-test"

  assume_role_policy = {
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  }

  policy_arns = [
    "arn:aws:iam::231322554539:policy/ohio-efs-policy",
    "arn:aws:iam::aws:policy/AmazonEC2FullAccess",
    "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  ]

  tags = {
    Environment = "Test"
    ManagedBy   = "terraform"
  }
}

module "karpenter_node_role" {
  source = "../../modules/iam"

  role_name = "KarpenterNodeRole-eks-sam-test"

  assume_role_policy = {
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  }

  policy_arns = [
    "arn:aws:iam::231322554539:policy/efk-efs-role",
    "arn:aws:iam::231322554539:policy/eks-efs-uat",
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
    "arn:aws:iam::aws:policy/AmazonEC2FullAccess",
    "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:aws:iam::aws:policy/AWSQuickSetupPatchPolicyBaselineAccess"
  ]

  tags = {
    Environment = "Test"
    ManagedBy   = "terraform"
  }
}

module "eks" {
  
  source = "../../modules/eks"
  name              = "sam-test"
  env               = "test+stag"
  cluster_role_arn  = module.eks_cluster_role.role_arn
  node_role_arn     = module.karpenter_node_role.role_arn

  subnet_ids = [
    "subnet-0cafa7e0c2c9b7441",
    "subnet-01a7ca5ae890e088c"
  ]
  ng_subnet_ids = [
    "subnet-0cafa7e0c2c9b7441",
    "subnet-01a7ca5ae890e088c"
  ]

  sg_ids = ["sg-0bb77ec25ca979f65"]

  public_cidrs = ["0.0.0.0/0"]

  node_groups = {
    jenkins = {
      desired = 1
      max     = 2
      min     = 1
      instance_types = ["r6g.large", "m6g.large"]
    }

    karpenter-new = {
      desired = 2
      max     = 4
      min     = 1
      instance_types = ["r6g.large", "m6g.large"]
    }
  }
}


#provider "helm" {
 # kubernetes = {
    #host                   = data.aws_eks_cluster.this.endpoint
    #cluster_ca_certificate = base64decode(
    #  data.aws_eks_cluster.this.certificate_authority[0].data
    #)
    #token = data.aws_eks_cluster_auth.this.token
  #}
#}

module "karpenter" {
  source = "../../modules/karpenter"

  cluster_name   = "sam-test"
  node_role_name = "KarpenterNodeRole-eks-sam-test"

  subnet_ids = [
    "subnet-0cafa7e0c2c9b7441",
    "subnet-01a7ca5ae890e088c"
  ]
  providers = {
    helm = helm
  }
}
