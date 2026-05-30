###################################################
# --- Lambda Function for Test the DB---- ---     #
###################################################
resource "aws_lambda_function" "test_db" {
  function_name = var.function_name

  filename         = "lambda_function.zip"
  source_code_hash = data.archive_file.python_lambda_package.output_base64sha256

  handler = "lambda_function.lambda_handler"
  runtime = "python3.12"

  memory_size = 1024
  timeout     = 30

  role = aws_iam_role.lambda_role.arn

  vpc_config {
    subnet_ids         = module.vpc.private_subnets
    security_group_ids = [aws_security_group.private_lambda_access.id]
  }

  environment {
    variables = {
      API_URL     = var.api_url
      DB_HOST     = var.db_host
      DB_USER     = var.db_user
      DB_PASSWORD = var.db_password
      DB_NAME     = var.db_name
    }
  }
}

data "archive_file" "python_lambda_package" {
  type        = "zip"
  source_dir  = "${path.module}/lambda/"
  output_path = "lambda_function.zip"
}

#######################################################
# --- Lambda Function for Insert data to the DB ---   #
#######################################################
resource "aws_lambda_function" "insert_data" {
  function_name = "${var.function_name}-insert"

  filename         = "lambda_function.zip"
  source_code_hash = data.archive_file.python_lambda_package.output_base64sha256

  handler = "insert_csv_function.lambda_handler"
  runtime = "python3.12"

  memory_size = 1024
  timeout     = 30

  role = aws_iam_role.lambda_role.arn

  vpc_config {
    subnet_ids         = module.vpc.private_subnets
    security_group_ids = [aws_security_group.private_lambda_access.id]
  }

  environment {
    variables = {
      API_URL     = var.api_url
      DB_HOST     = var.db_host
      DB_USER     = var.db_user
      DB_PASSWORD = var.db_password
      DB_NAME     = var.db_name
    }
  }
}

#######################################################
# --- Lambda Function for Insert data to the DB ---   #
#######################################################
resource "aws_lambda_function" "read_data" {
  function_name = "${var.function_name}-read"

  filename         = "lambda_function.zip"
  source_code_hash = data.archive_file.python_lambda_package.output_base64sha256

  handler = "read_table_function.lambda_handler"
  runtime = "python3.12"

  memory_size = 1024
  timeout     = 30

  role = aws_iam_role.lambda_role.arn

  vpc_config {
    subnet_ids         = module.vpc.private_subnets
    security_group_ids = [aws_security_group.private_lambda_access.id]
  }

  environment {
    variables = {
      API_URL     = var.api_url
      DB_HOST     = var.db_host
      DB_USER     = var.db_user
      DB_PASSWORD = var.db_password
      DB_NAME     = var.db_name
    }
  }
}

###################################################
# --- Lambda Roles and POlicies Resources ---     #
###################################################


resource "aws_iam_role" "lambda_role" {
  name               = "${var.function_name}-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role_policy_document.json
}


data "aws_iam_policy_document" "lambda_assume_role_policy_document" {
  statement {
    actions = ["sts:AssumeRole"]
    effect  = "Allow"
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "lambda_basic_role_policy_document" {
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]

    resources = ["arn:aws:logs:*:*:*"]
  }

  #   statement {
  #     effect = "Allow"

  #     actions = [
  #       "eks:DescribeCluster"
  #     ]

  #     resources = [
  #       # hypotetical eks arn, it does not exist!
  #       "arn:aws:eks:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:cluster/your-cluster-name"
  #     ]
  #   }

  statement {
    effect = "Allow"

    actions = [
      "ec2:CreateNetworkInterface",
      "ec2:DescribeNetworkInterfaces",
      "ec2:DeleteNetworkInterface",
      "ec2:DescribeTags",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeInstances"
    ]

    resources = [
      "*"
    ]
  }

  statement {
    effect = "Allow"

    actions = [
      "ecr:GetAuthorizationToken"
    ]

    resources = [
      "*",
    ]
  }
}

resource "aws_iam_policy" "lambda_basic_role_policy_document" {
  name        = "${var.function_name}_policy"
  description = "Container lambda basic policy"
  policy      = data.aws_iam_policy_document.lambda_basic_role_policy_document.json
}

resource "aws_iam_role_policy_attachment" "container_lambda_policy" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_basic_role_policy_document.arn
}