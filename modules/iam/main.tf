
resource "aws_iam_role" "this" {
  name               = var.role_name
  assume_role_policy = var.trust_policy
}

resource "aws_iam_policy" "this" {

  count = var.policy_name != null && var.policy_document != null ? 1 : 0


  name   = var.policy_name
  policy = var.policy_document
  
}


resource "aws_iam_role_policy_attachment" "custom" {
  count = var.policy_name != null && var.policy_document != null ? 1 : 0

  role       = aws_iam_role.this.name
  policy_arn = aws_iam_policy.this[0].arn
}


resource "aws_iam_role_policy_attachment" "managed" {
  for_each = toset(var.managed_policy_arns)

  role       = aws_iam_role.this.name
  policy_arn = each.value
}