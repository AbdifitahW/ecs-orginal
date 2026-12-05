I decided to document my project of self deploying Fider on AWS with DevOps best practices in mind. Fider is a feature feedback tool use to garner interest on newly released improvements or updates to an application. We are planning to use a bit differently to garner feedback and future programming interests here at WEE Serve Youth.

One thing Unique about this initiative is we are planning to take full advantage of the AWS Non Profit program which allows small to large organizations take advantage of AWS services with the use of credits. Take a look at techsoup page to dive into all the discounted and Free initiatives that are available.


The fider app comprises of a few main services, a database for backend storage, a mail server for email messages, and object store for static images. We will be using PostgresSQL on RDS, SES, and S3 to support our App. 
