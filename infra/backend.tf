terraform {
  backend "s3" {
    bucket = "obinna-backends"
    key    = "faker/faker.tfstate"
    region = "eu-west-2"
  }
}
