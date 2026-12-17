resource "aws_iam_role" "ssm_ec2" {
  provider = aws.spoke_sg
  name     = "ssm-3region-spoke-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  provider   = aws.spoke_sg
  role       = aws_iam_role.ssm_ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ssm_ec2" {
  provider = aws.spoke_sg
  name     = "ssm-3region-spoke-ec2-profile"
  role     = aws_iam_role.ssm_ec2.name
}
