# ==============================
# IAM Role for Finomics
# ==============================
resource "aws_iam_role" "finomics_role" {
  name = var.role_name
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = var.trusted_account_arn
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# ==============================
# Inline IAM Policy for Finomics Role
# ==============================
resource "aws_iam_role_policy" "finomics_policy" {
  name = var.extra_policy_name
  role = aws_iam_role.finomics_role.id

  policy = jsonencode({
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "CostExplorerAndOrgAPIs",
      "Effect": "Allow",
      "Action": [
        "ce:GetCostAndUsage",
        "ce:GetCostForecast",
        "ce:GetDimensionValues",
        "ce:GetTags",
        "ce:ListCostAllocationTags",
        "ce:GetRightsizingRecommendation",
        "ce:GetSavingsPlansUtilizationDetails",
        "ce:GetSavingsPlansPurchaseRecommendation",
        "ce:GetSavingsPlansCoverage",
        "ce:GetSavingsPlansUtilization",
        "ce:GetReservationUtilization",
        "ce:GetReservationCoverage",
        "ce:GetReservationPurchaseRecommendation",
        "cost-optimization-hub:ListRecommendations",
        "cost-optimization-hub:ListRecommendationSummaries",
        "cost-optimization-hub:GetPreferences",
        "cost-optimization-hub:GetRecommendation",
        "organizations:DescribeOrganization",
        "organizations:DescribeAccount",
        "organizations:ListAccounts",
        "organizations:ListParents",
        "organizations:ListAccountsForParent",
        "organizations:ListRoots"
      ],
      "Resource": "*"
    },
    {
      "Sid": "ResourceDetailsAndMetrics",
      "Effect": "Allow",
      "Action": [
        "sts:GetCallerIdentity",
        "tag:GetResources",
        "tag:GetTagKeys",
        "tag:GetTagValues",

        "cloudwatch:GetMetricData",
        "cloudwatch:GetMetricStatistics",
        "cloudwatch:ListMetrics",
        "cloudwatch:DescribeAlarms",
        "cloudwatch:ListDashboards",
        "logs:DescribeLogGroups",
        "logs:DescribeLogStreams",
        "logs:DescribeMetricFilters",

        "compute-optimizer:GetEnrollmentStatus",
        "compute-optimizer:GetEnrollmentStatusesForOrganization",
        "compute-optimizer:GetRecommendationSummaries",
        "compute-optimizer:GetRecommendationPreferences",
        "compute-optimizer:GetEC2InstanceRecommendations",
        "compute-optimizer:GetAutoScalingGroupRecommendations",
        "compute-optimizer:GetECSServiceRecommendations",
        "compute-optimizer:GetEBSVolumeRecommendations",
        "compute-optimizer:GetLambdaFunctionRecommendations",
        "compute-optimizer:GetRDSDatabaseRecommendations",
        "compute-optimizer:GetLicenseRecommendations",
        "compute-optimizer:GetIdleRecommendations",

        "support:DescribeTrustedAdvisorChecks",
        "support:DescribeTrustedAdvisorCheckResult",
        "support:DescribeTrustedAdvisorCheckSummaries",

        "autoscaling:DescribeAutoScalingGroups",
        "autoscaling:DescribePolicies",

        "ec2:DescribeInstances",
        "ec2:DescribeTags",
        "ec2:DescribeVolumes",
        "ec2:DescribeSnapshots",
        "ec2:DescribeVpcs",
        "ec2:DescribeSubnets",
        "ec2:DescribeSecurityGroups",
        "ec2:DescribeNetworkInterfaces",
        "ec2:DescribeRouteTables",
        "ec2:DescribeInternetGateways",
        "ec2:DescribeNatGateways",
        "ec2:DescribeAddresses",
        "ec2:DescribeKeyPairs",
        "ec2:DescribeAvailabilityZones",
        "ec2:DescribeRegions",
        "ec2:DescribePlacementGroups",
        "ec2:DescribeVpcPeeringConnections",
        "ec2:DescribeVpcEndpoints",
        "ec2:DescribeReservedInstances",
        "ec2:DescribeImages",
        "ec2:DescribeInstanceTypes",

        "bedrock:GetFoundationModel",
        "bedrock:ListFoundationModels",
        "bedrock:ListCustomModels",
        "bedrock:GetCustomModel",
        "bedrock:GetProvisionedModelThroughput",
        "bedrock:ListProvisionedModelThroughputs",
        "bedrock:ListTagsForResource",
        "bedrock:GetModelInvocationLoggingConfiguration",

        "apigateway:GET",

        "cloudformation:ListStacks",
        "cloudformation:DescribeStacks",
        "cloudformation:ListStackResources",
        "cloudformation:DescribeStackResources",
        "cloudformation:DescribeStackEvents",
        "cloudformation:GetTemplate",

        "cloudfront:ListDistributions",
        "cloudfront:GetDistribution",
        "cloudfront:ListFunctions",
        "cloudfront:ListCachePolicies",
        "cloudfront:ListOriginRequestPolicies",
        "cloudfront:ListTagsForResource",

        "dynamodb:ListTables",
        "dynamodb:DescribeTable",
        "dynamodb:ListGlobalTables",
        "dynamodb:DescribeGlobalTable",
        "dynamodb:DescribeTimeToLive",
        "dynamodb:ListBackups",
        "dynamodb:ListTagsOfResource",

        "ecr:DescribeRepositories",
        "ecr:DescribeImages",
        "ecr:GetRepositoryPolicy",
        "ecr:ListImages",
        "ecr:ListTagsForResource",

        "ecs:ListClusters",
        "ecs:DescribeClusters",
        "ecs:ListServices",
        "ecs:DescribeServices",
        "ecs:ListTasks",
        "ecs:DescribeTasks",
        "ecs:ListTaskDefinitions",
        "ecs:DescribeTaskDefinition",
        "ecs:ListContainerInstances",
        "ecs:DescribeContainerInstances",

        "elasticfilesystem:DescribeFileSystems",
        "elasticfilesystem:DescribeMountTargets",
        "elasticfilesystem:DescribeAccessPoints",
        "elasticfilesystem:DescribeLifecycleConfiguration",

        "eks:ListClusters",
        "eks:DescribeCluster",
        "eks:ListNodegroups",
        "eks:DescribeNodegroup",
        "eks:ListAddons",
        "eks:DescribeAddon",
        "eks:ListFargateProfiles",

        "elasticache:DescribeCacheClusters",
        "elasticache:DescribeReplicationGroups",
        "elasticache:DescribeCacheSubnetGroups",
        "elasticache:DescribeCacheParameterGroups",
        "elasticache:ListTagsForResource",

        "elasticloadbalancing:DescribeLoadBalancers",
        "elasticloadbalancing:DescribeTargetGroups",
        "elasticloadbalancing:DescribeListeners",
        "elasticloadbalancing:DescribeRules",
        "elasticloadbalancing:DescribeTags",
        "elasticloadbalancing:DescribeTargetHealth",

        "es:ListDomainNames",
        "es:DescribeDomains",
        "es:DescribeDomain",
        "es:ListTags",

        "glacier:ListVaults",
        "glacier:DescribeVault",
        "glacier:ListJobs",
        "glacier:GetVaultNotifications",

        "glue:GetJobs",
        "glue:GetJob",
        "glue:GetDatabases",
        "glue:GetTables",
        "glue:GetCrawlers",
        "glue:GetCrawler",
        "glue:GetConnections",
        "glue:GetDevEndpoints",
        "glue:GetTriggers",

        "lambda:ListFunctions",
        "lambda:GetFunction",
        "lambda:GetFunctionConfiguration",
        "lambda:ListEventSourceMappings",
        "lambda:ListAliases",
        "lambda:ListVersionsByFunction",
        "lambda:ListTags",

        "rds:DescribeDBInstances",
        "rds:DescribeDBClusters",
        "rds:DescribeDBClusterEndpoints",
        "rds:DescribeDBSnapshots",
        "rds:DescribeDBSubnetGroups",
        "rds:DescribeDBParameterGroups",
        "rds:ListTagsForResource",

        "s3:ListAllMyBuckets",
        "s3:ListBucket",
        "s3:GetObject",
        "s3:GetBucketLocation",
        "s3:GetEncryptionConfiguration",
        "s3:GetBucketVersioning",
        "s3:GetBucketTagging",
        "s3:GetBucketLogging",
        "s3:GetLifecycleConfiguration",
        "s3:GetBucketPublicAccessBlock",
        "s3:GetBucketAcl",
        "s3:GetBucketPolicy",
        "s3:GetBucketPolicyStatus",
        "s3:GetBucketNotification",
        "s3:GetReplicationConfiguration",

        "sns:ListTopics",
        "sns:GetTopicAttributes",
        "sns:ListSubscriptionsByTopic",
        "sns:ListSubscriptions",
        "sns:ListTagsForResource",

        "sqs:ListQueues",
        "sqs:GetQueueAttributes",
        "sqs:ListQueueTags",

        "ssm:DescribeInstanceInformation",
        "ssm:DescribeParameters",
        "ssm:ListDocuments",
        "ssm:GetInventory",
        "ssm:DescribePatchBaselines",
        "ssm:ListAssociations",

        "states:ListStateMachines",
        "states:DescribeStateMachine",
        "states:ListExecutions",
        "states:DescribeExecution",
        "states:ListActivities",
        "states:ListTagsForResource",

        "redshift:DescribeClusters",
        "redshift:DescribeNodeConfigurationOptions",
        "redshift:DescribeReservedNodes",
        "redshift:DescribeClusterSnapshots",
        "redshift:DescribeClusterSubnetGroups",
        "redshift:DescribeClusterParameterGroups",
        "redshift:DescribeTags",

        "kinesis:ListStreams",
        "kinesis:DescribeStream",
        "kinesis:DescribeStreamSummary",
        "kinesis:ListTagsForStream",

        "firehose:ListDeliveryStreams",
        "firehose:DescribeDeliveryStream",
        "firehose:ListTagsForDeliveryStream",

        "kafka:ListClusters",
        "kafka:ListClustersV2",
        "kafka:DescribeCluster",
        "kafka:DescribeClusterV2",
        "kafka:ListConfigurations",
        "kafka:ListTagsForResource",

        "elasticmapreduce:ListClusters",
        "elasticmapreduce:DescribeCluster",
        "elasticmapreduce:ListInstances",
        "elasticmapreduce:ListInstanceGroups",

        "timestream:ListDatabases",
        "timestream:DescribeDatabase",
        "timestream:ListTables",
        "timestream:DescribeTable",
        "timestream:ListTagsForResource",

        "sagemaker:ListEndpoints",
        "sagemaker:DescribeEndpoint",
        "sagemaker:DescribeEndpointConfig",
        "sagemaker:ListNotebookInstances",
        "sagemaker:DescribeNotebookInstance",
        "sagemaker:ListTrainingJobs",
        "sagemaker:DescribeTrainingJob",
        "sagemaker:ListTags",

        "memorydb:DescribeClusters",
        "memorydb:DescribeSubnetGroups",
        "memorydb:DescribeParameterGroups",
        "memorydb:ListTags",

        "dax:DescribeClusters",
        "dax:DescribeSubnetGroups",
        "dax:DescribeParameterGroups",
        "dax:ListTags",

        "apprunner:ListServices",
        "apprunner:DescribeService",
        "apprunner:ListTagsForResource",

        "batch:DescribeComputeEnvironments",
        "batch:DescribeJobQueues",
        "batch:DescribeJobDefinitions",
        "batch:ListJobs",
        "batch:ListTagsForResource",

        "lightsail:GetInstances",
        "lightsail:GetRelationalDatabases",
        "lightsail:GetLoadBalancers",
        "lightsail:GetContainerServices",
        "lightsail:GetDisks",

        "mq:ListBrokers",
        "mq:DescribeBroker",
        "mq:ListTags"
      ],
      "Resource": "*"
    }
  ]
})
}
