---
title: HHC 2022 - Cloud Ring Walkthrough
date: 2023-01-06 22:04:16 -0800
last_modified_at: 2023-01-09 09:10:26 -0800
render_with_liquid: false
description: The walkthrough for the Cloud Ring, the fourth of 5 rings in the 2022 Holiday Hack Challenge
image:
  path: /content/images/2023/01/kringlecon-4.png
author: thezentester
slug: hhc-2022-cloud-ring-walkthrough
redirect_from:
- /hhc-2022-cloud-ring-walkthrough/
categories: [CTFs]
tags: [Holiday Hack Challenge, HHC 2022, SANS]
---

<h2 id="41-aws-cli-intro">4.1 AWS CLI Intro</h2>

### Objective {#objective}

Try out some basic AWS command line skills in this terminal. Talk to Jill Underpole in the Cloud Ring for hints.

### Walkthrough {#walkthrough}

```bash
elf@8bf7f588136b:~$ aws configure
AWS Access Key ID [None]: REDACTED_AWS_ACCESS_KEY_ID 
AWS Secret Access Key [None]: REDACTED_AWS_SECRET_ACCESS_KEY
Default region name [None]: us-east-1
Default output format [None]: 
elf@8bf7f588136b:~$ 
```
{: data-label="Terminal transcript" }

#### Step 2 {#step-2}

```bash
Excellent! To finish, please get your caller identity using the AWS command line. For more details please reference:
$ aws sts help
or reference:
https://awscli.amazonaws.com/v2/documentation/api/latest/reference/sts/index.html
```
{: data-label="Terminal transcript" }

### Answer {#answer}

```bash
elf@8bf7f588136b:~$ aws sts get-caller-identity
{
    "UserId": "REDACTED_AWS_ACCESS_KEY_ID",
    "Account": "602143214321",
    "Arn": "arn:aws:iam::602143214321:user/elf_helpdesk"
}
```
{: data-commands="1" }

<h2 id="42-find-the-next-objective">4.2 Find the Next Objective</h2>

Talk to Jill Underpole for the next objective.

As with all the other "Find the Next Objective" tasks, find the character in the hall, and chat with them to find the next objective.

<h2 id="43-trufflehog-search">4.3 Trufflehog Search</h2>

### Objective {#objective-1}

Use Trufflehog to find secrets in a Git repo. Work with Jill Underpole in the Cloud Ring for hints. What's the name of the file that has AWS credentials?

### Hints {#hints}

<ul><li>You can search for secrets in a Git repo with <code>trufflehog git https://some.repo/here.git</code></li><li>If you want to look at an older code commit with git, you can <code>git checkout CommitNumberHere</code></li></ul>

### Walkthrough {#walkthrough-1}

#### Use Trufflehog to find credentials in the Gitlab instance at [https://haugfactory.com/asnowball/aws_scripts.git](https://haugfactory.com/asnowball/aws_scripts.git). {#use-trufflehog-to-find-credentials-in-the-gitlab-instance-at-httpshaugfactorycomasnowballawsscriptsgit}

Configure these credentials for us-east-1 and then run:<br/>\`\`$ aws sts get-caller-identity\`

##### Commands {#commands}

Run trufflehog, pointing towards the git repository.  It mentions a specific commit to look at.

```bash
elf@6103cc444d71:~/aws_scripts$ trufflehog git https://haugfactory.com/asnowball/aws_scripts.gi
t                                                                                              
🐷🔑🐷  TruffleHog. Unearth your secrets. 🐷🔑🐷                                               5/338]
                                                                                               
Found unverified result 🐷🔑❓                                                                 38]
Detector Type: AWS                                                                             
Decoder Type: PLAIN                                                                            
Raw result: REDACTED_AWS_ACCESS_KEY_ID                                                               
Line: 6                                                                                        
Commit: 106d33e1ffd53eea753c1365eafc6588398279b5                                               
File: put_policy.py                                                                            
Email: asnowball <alabaster@northpolechristmastown.local>                                      
Repository: https://haugfactory.com/asnowball/aws_scripts.git                                  
Timestamp: 2022-09-07 07:53:12 -0700 -0700    
```
{: data-label="Terminal transcript" }

Checkout that commit (`106d33e1ffd53eea753c1365eafc6588398279b5`) mentioned in the trufflehog output.

```bash

elf@6103cc444d71:~/aws_scripts$ git checkout 106d33e1ffd53eea753c1365eafc6588398279b5          
Note: switching to '106d33e1ffd53eea753c1365eafc6588398279b5'.                                 

<--  Truncated for Brevity -->

```
{: data-commands="2" }

Read the file mentioned from the trufflehog output, `put_policy.py`, which provides the necessary credentials to run `aws configure`

```bash
elf@6103cc444d71:~/aws_scripts$ cat put_policy.py 
import boto3
import json


iam = boto3.client('iam',
    region_name='us-east-1',
    aws_access_key_id="REDACTED_AWS_ACCESS_KEY_ID",
    aws_secret_access_key="REDACTED_AWS_SECRET_ACCESS_KEY",
)
# arn:aws:ec2:us-east-1:accountid:instance/*
response = iam.put_user_policy(
    PolicyDocument='{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Action":["ssm:SendC
ommand"],"Resource":["arn:aws:ec2:us-east-1:748127089694:instance/i-0415bfb7dcfe279c5","arn:aws
:ec2:us-east-1:748127089694:document/RestartServices"]}]}',
    PolicyName='AllAccessPolicy',
    UserName='nwt8_test',
)


```
{: data-commands="1" }

```bash
elf@6103cc444d71:~/aws_scripts$ aws configure
AWS Access Key ID [None]: REDACTED_AWS_ACCESS_KEY_ID
AWS Secret Access Key [None]: REDACTED_AWS_SECRET_ACCESS_KEY
Default region name [None]: us-east-1
Default output format [None]:

```
{: data-label="Terminal transcript" }

Follow the question's initial instructions, and run `get-caller-identity`

```bash
elf@6103cc444d71:~/aws_scripts$ aws sts get-caller-identity
{
    "UserId": "AIDAJNIAAQYHIAAHDDRA",
    "Account": "602123424321",
    "Arn": "arn:aws:iam::602123424321:user/haug"
}
```
{: data-commands="1" }

<h2 id="44-find-the-next-objective">4.4 Find the Next Objective</h2>

Talk to Gerty Snowburrow to find the next objective

<h2 id="45-exploitation-via-aws-cli">4.5 Exploitation via AWS CLI</h2>

### Objective {#objective-2}

Flex some more advanced AWS CLI skills to escalate privileges! Help Gerty Snowburrow in the Cloud Ring to get hints for this challenge.

### Walkthrough {#walkthrough-2}

Open the Raspberry Pi next to Gerty, and begin to answer the questions in the upper pane.  Each successful command run will load the next question.

#### Managed (think: shared) policies can be attached to multiple users. Use the AWS CLI to find any policies attached to your user. {#managed-think-shared-policies-can-be-attached-to-multiple-users-use-the-aws-cli-to-find-any-policies-attached-to-your-user}

```bash
elf@6103cc444d71:~/aws_scripts$ aws iam list-attached-user-policies --user-name haug
{
    "AttachedPolicies": [
        {
            "PolicyName": "TIER1_READONLY_POLICY",
            "PolicyArn": "arn:aws:iam::602123424321:policy/TIER1_READONLY_POLICY"
        }
    ],
    "IsTruncated": false
}
elf@6103cc444d71:~/aws_scripts$ 
```
{: data-commands="1" }

#### Now, view or get the policy that is attached to your user. {#now-view-or-get-the-policy-that-is-attached-to-your-user}

```bash
elf@6103cc444d71:~/aws_scripts$ aws iam get-policy --policy-arn "arn:aws:iam::602123424321:policy/TIER1_READONLY_POLICY"
{
    "Policy": {
        "PolicyName": "TIER1_READONLY_POLICY",
        "PolicyId": "ANPAYYOROBUERT7TGKUHA",
        "Arn": "arn:aws:iam::602123424321:policy/TIER1_READONLY_POLICY",
        "Path": "/",
        "DefaultVersionId": "v1",
        "AttachmentCount": 11,
        "PermissionsBoundaryUsageCount": 0,
        "IsAttachable": true,
        "Description": "Policy for tier 1 accounts to have limited read only access to certain resources in IAM, S3, and LAMBDA.",
        "CreateDate": "2022-06-21 22:02:30+00:00",
        "UpdateDate": "2022-06-21 22:10:29+00:00",
        "Tags": []
    }
}
```
{: data-commands="1" }

#### Attached policies can have multiple versions. View the default version of this policy. {#attached-policies-can-have-multiple-versions-view-the-default-version-of-this-policy}

```bash
elf@6103cc444d71:~/aws_scripts$ aws iam get-policy-version --policy-arn "arn:aws:iam::602123424321:policy/TIER1_READONLY_POLICY" --version-id "v1"                                            
{                                                                                              
    "PolicyVersion": {                                                                         
        "Document": {   
            "Version": "2012-10-17",                                                   [23/827]
            "Statement": [                                                                     
                {                                                                              
                    "Effect": "Allow",                                                         
                    "Action": [                                                                
                        "lambda:ListFunctions",                                                
                        "lambda:GetFunctionUrlConfig"                                          
                    ],                                                                         
                    "Resource": "*"                                                            
                },                                                                             
                {                                                                              
                    "Effect": "Allow",                                                         
                    "Action": [                                                                
                        "iam:GetUserPolicy",                                                   
                        "iam:ListUserPolicies",                                                
                        "iam:ListAttachedUserPolicies"                                         
                    ],                                                                         
                    "Resource": "arn:aws:iam::602123424321:user/${aws:username}"               
                },                                                                             
                {                                                                              
                    "Effect": "Allow",  
                   "Action": [                                                         [2/827]
                        "iam:GetPolicy",                                                       
                        "iam:GetPolicyVersion"                                                 
                    ],
                    "Resource": "arn:aws:iam::602123424321:policy/TIER1_READONLY_POLICY"
                },
                {
                    "Effect": "Deny",
                    "Principal": "*",
                    "Action": [
                        "s3:GetObject",
                        "lambda:Invoke*"
                    ],
                    "Resource": "*"
                }
            ]
        },
        "VersionId": "v1",
        "IsDefaultVersion": false,
        "CreateDate": "2022-06-21 22:02:30+00:00"
    }
}
```
{: data-commands="1" }

#### Inline policies are policies that are unique to a particular identity or resource. Use the AWS CLI to list the inline policies associated with your user. {#inline-policies-are-policies-that-are-unique-to-a-particular-identity-or-resource-use-the-aws-cli-to-list-the-inline-policies-associated-with-your-user}

```bash
elf@6103cc444d71:~/aws_scripts$ aws iam list-user-policies --user-name haug
{
    "PolicyNames": [
        "S3Perms"
    ],
    "IsTruncated": false
}
```
{: data-commands="1" }

#### Now, use the AWS CLI to get the only inline policy for your user. {#now-use-the-aws-cli-to-get-the-only-inline-policy-for-your-user}

```bash
elf@b3b29f0abc10:~/aws_scripts$ aws iam get-user-policy --user-name haug --policy-name S3Perms
{
    "UserPolicy": {
        "UserName": "haug",
        "PolicyName": "S3Perms",
        "PolicyDocument": {
            "Version": "2012-10-17",
            "Statement": [
                {
                    "Effect": "Allow",
                    "Action": [
                        "s3:ListObjects"
                    ],
                    "Resource": [
                        "arn:aws:s3:::smogmachines3",
                        "arn:aws:s3:::smogmachines3/*"
                    ]
                }
            ]
        }
    },
    "IsTruncated": false
}
```
{: data-commands="1" }

#### The inline user policy named S3Perms disclosed the name of an S3 bucket that you have permissions to list objects.  List those objects! {#the-inline-user-policy-named-s3perms-disclosed-the-name-of-an-s3-bucket-that-you-have-permissions-to-list-objects-list-those-objects}

The aws s3 command to list functions can be found here:<br/>[https://awscli.amazonaws.com/v2/documentation/api/latest/reference/s3api/index.html](https://awscli.amazonaws.com/v2/documentation/api/latest/reference/s3api/index.html)

```bash
elf@b3b29f0abc10:~/aws_scripts$ aws s3api list-objects --bucket smogmachines3                  
{                                                                                              
    "IsTruncated": false,                                                                      
    "Marker": "",                                                                              
    "Contents": [                                                                              
        {                                                                                      
            "Key": "coal-fired-power-station.jpg",                                             
            "LastModified": "2022-09-23 20:40:44+00:00",                                       
            "ETag": "\"1c70c98bebaf3cff781a8fd3141c2945\"",                                    
            "Size": 59312,                                                                     
            "StorageClass": "STANDARD",                                                        
            "Owner": {                                                                         
                "DisplayName": "grinchum",                                                     
                "ID": "15f613452977255d09767b50ac4859adbb2883cd699efbabf12838fce47c5e60"       
            }                                                                                  
        },                                                                                     
        {                                                                                      
            "Key": "industry-smog.png",                                                        
            "LastModified": "2022-09-23 20:40:47+00:00",                                       
            "ETag": "\"c0abe5cb56b7a33d39e17f430755e615\"",                                    
            "Size": 272528,                                                                    
            "StorageClass": "STANDARD",                                                        
            "Owner": {                                                                         
                "DisplayName": "grinchum",                                                     
                "ID": "15f613452977255d09767b50ac4859adbb2883cd699efbabf12838fce47c5e60"       
            }                                                                                  
        },                                                                                     
        {                                                                                      
            "Key": "pollution-smoke.jpg",                                                      
            "LastModified": "2022-09-23 20:40:43+00:00",                                       
            "ETag": "\"465b675c70d73027e13ffaec1a38beec\"",
            "Size": 33064,
            "StorageClass": "STANDARD",
            "Owner": {
                "DisplayName": "grinchum",
                "ID": "15f613452977255d09767b50ac4859adbb2883cd699efbabf12838fce47c5e60"
            }
        },
        {
            "Key": "pollution.jpg",
            "LastModified": "2022-09-23 20:40:45+00:00",
            "ETag": "\"d40d1db228c9a9b544b4c552df712478\"",
            "Size": 81775,
            "StorageClass": "STANDARD",
            "Owner": {
                "DisplayName": "grinchum",
                "ID": "15f613452977255d09767b50ac4859adbb2883cd699efbabf12838fce47c5e60"
            }
        },
       {
            "Key": "power-station-smoke.jpg",
            "LastModified": "2022-09-23 20:40:48+00:00",
            "ETag": "\"2d7a8c8b8f5786103769e98afacf57de\"",
            "Size": 45264,
            "StorageClass": "STANDARD",
            "Owner": {
                "DisplayName": "grinchum",
                "ID": "15f613452977255d09767b50ac4859adbb2883cd699efbabf12838fce47c5e60"
            }
        },
        {
            "Key": "smog-power-station.jpg",
            "LastModified": "2022-09-23 20:40:46+00:00",
            "ETag": "\"0e69b8d53d97db0db9f7de8663e9ec09\"",
            "Size": 32498,
            "StorageClass": "STANDARD",
            "Owner": {
                "DisplayName": "grinchum",
                "ID": "15f613452977255d09767b50ac4859adbb2883cd699efbabf12838fce47c5e60"
            }
        },
        {
            "Key": "smogmachine_lambda_handler_qyJZcqvKOthRMgVrAJqq.py",
            "LastModified": "2022-09-26 16:31:33+00:00",
            "ETag": "\"fd5d6ab630691dfe56a3fc2fcfb68763\"",
            "Size": 5823,
            "StorageClass": "STANDARD",
            "Owner": {
                "DisplayName": "grinchum",
                "ID": "15f613452977255d09767b50ac4859adbb2883cd699efbabf12838fce47c5e60"
            }
        }
    ],
    "Name": "smogmachines3",
    "Prefix": "",
    "MaxKeys": 1000,
    "EncodingType": "url"
}
```
{: data-commands="1" }

#### The attached user policy provided you several Lambda privileges. Use the AWS CLI to list Lambda functions. {#the-attached-user-policy-provided-you-several-lambda-privileges-use-the-aws-cli-to-list-lambda-functions}

The aws lambda command to list functions can be found here:<br/>[https://awscli.amazonaws.com/v2/documentation/api/latest/reference/lambda/index.html](https://awscli.amazonaws.com/v2/documentation/api/latest/reference/lambda/index.html)

```bash
elf@b3b29f0abc10:~/aws_scripts$ aws lambda list-functions
{
    "Functions": [
        {
            "FunctionName": "smogmachine_lambda",
            "FunctionArn": "arn:aws:lambda:us-east-1:602123424321:function:smogmachine_lambda",
            "Runtime": "python3.9",
            "Role": "arn:aws:iam::602123424321:role/smogmachine_lambda",
            "Handler": "handler.lambda_handler",
            "CodeSize": 2126,
            "Description": "",
            "Timeout": 600,
            "MemorySize": 256,
            "LastModified": "2022-09-07T19:28:23.634+0000",
            "CodeSha256": "GFnsIZfgFNA1JZP3TgTI0tIavOpDLiYlg7oziWbtRsa=",
            "Version": "$LATEST",
            "VpcConfig": {
                "SubnetIds": [
                    "subnet-8c80a9cb8b3fa5505"
                ],
                "SecurityGroupIds": [
                    "sg-b51a01f5b4711c95c"
                ],
                "VpcId": "vpc-85ea8596648f35e00"
            },
            "Environment": {
                "Variables": {
                    "LAMBDASECRET": "975ceab170d61c75",
                    "LOCALMNTPOINT": "/mnt/smogmachine_files"
                }
            },
            "TracingConfig": {
                "Mode": "PassThrough"
            },
            "RevisionId": "7e198c3c-d4ea-48dd-9370-e5238e9ce06e",
            "FileSystemConfigs": [
                {
                    "Arn": "arn:aws:elasticfilesystem:us-east-1:602123424321:access-point/fsap-db3277b03c6e975d2",
                    "LocalMountPath": "/mnt/smogmachine_files"
                }
            ],
            "PackageType": "Zip",
            "Architectures": [
                "x86_64"
            ],
            "EphemeralStorage": {
                "Size": 512
            }
        }
    ]
}
```
{: data-commands="1" }

#### Lambda functions can have public URLs from which they are directly accessible. Use the AWS CLI to get the configuration containing the public URL of the Lambda function. {#lambda-functions-can-have-public-urls-from-which-they-are-directly-accessible-use-the-aws-cli-to-get-the-configuration-containing-the-public-url-of-the-lambda-function}

The aws lambda command to get the function URL config can be found here:<br/>[https://awscli.amazonaws.com/v2/documentation/api/latest/reference/lambda/index.html](https://awscli.amazonaws.com/v2/documentation/api/latest/reference/lambda/index.html)

```bash
elf@b3b29f0abc10:~/aws_scripts$ aws lambda get-function-url-config --function-name smogmachine_lambda
{
    "FunctionUrl": "https://rxgnav37qmvqxtaksslw5vwwjm0suhwc.lambda-url.us-east-1.on.aws/",
    "FunctionArn": "arn:aws:lambda:us-east-1:602123424321:function:smogmachine_lambda",
    "AuthType": "AWS_IAM",
    "Cors": {
        "AllowCredentials": false,
        "AllowHeaders": [],
        "AllowMethods": [
            "GET",
            "POST"
        ],
        "AllowOrigins": [
            "*"
        ],
        "ExposeHeaders": [],
        "MaxAge": 0
    },
    "CreationTime": "2022-09-07T19:28:23.808713Z",
    "LastModifiedTime": "2022-09-07T19:28:23.808713Z"
```
{: data-commands="1" }

## GLORRYYYYY {#glorryyyyy}

Completing the Exploitation via AWS CLI Command line is the last objective and allows us to recover the Cloud Ring!!! GLORY!!!!

## More Walkthroughs {#more-walkthroughs}

Below are the other walkthroughs for the 2022 Holiday Hack Challenge:

<ul><li><a href="/posts/hhc-2022-orientation-walkthrough/">Orientation</a></li><li><a href="/posts/hhc-2022-tolkien-ring-walkthrough/">Tolkien Ring</a></li><li><a href="/posts/hhc-elfen-ring-walkthrough/">Elfen Ring</a> </li><li><a href="/posts/hhc-2022-web-ring-walkthrough/">Web Ring</a></li><li><a href="/posts/hhc-2022-ring-of-fire-walkthrough/">Ring of Fire</a></li></ul>
