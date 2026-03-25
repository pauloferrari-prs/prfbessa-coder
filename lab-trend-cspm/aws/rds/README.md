## Passo a Passo Preparação AWS: RDS

### 1) Criar o RDS: db-lab-php-app-ec2

4. Declare a variável no seu terminal a seguir: `export ADMIN_CIDR="$(curl -s https://checkip.amazonaws.com)/32"`



1. Abrir o path: `./lab-trend-cspm/aws/rds`
2. Testar a conexão do AWS CLI com a sua conta: `aws sts get-caller-identity`
   - Caso dê falha, fazer o login rodando o comando: `aws login`
3. Preparando o script para execução (Permissão): `chmod +x deploy-rds-lab-php-app.sh`
4. Declare a variável das 2 Subnets (Private e Public) da VPC criada, no seu terminal a seguir:

```bash
export DB_SUBNET_ID_AZ1=subnet-0d7085350308a889f
export DB_SUBNET_ID_AZ2=subnet-06881d7e6be764611
```

5. Rodar o Script: `./deploy-rds-lab-php-app.sh`
6. Acompanhar a criação no terminal (Output) ou no Painel do Cloudformation na AWS:

![alt text](../../medias_repo/RDS_CF_STACK.png)

<br>

7. Quando o script finalizar com sucesso, aparecerá essa tela do Describe Stack:

<br>

![alt text](../../medias_repo/RDS_CREATE_OK_CF_1.png)
![alt text](../../medias_repo/RDS_CREATE_OK_CF_2.png)

<br>

8. Abrir o RDS no Console (Web UI) da AWS: (https://us-east-1.console.aws.amazon.com/rds/home?region=us-east-1#databases:) e adicionar o EC2 Connection (Connected compute resources)
  - a. Setup EC2 Connection > Selecionar a Instância EC2 criada para o LAB
  - b. Confirmar no Set Up

<br>

#### Observação Rollback AWS Cloudformation Stack:

Se ocorrer algum erro na stack de Cloudformation, recomendo excluir a stack para melhor controle das stacks e acompanhamento.
Nesse caso esperar finalizar o Rollback da Stack, depois de finalizado rodar os comando a seguir:

```bash
aws cloudformation delete-stack \
  --region us-east-1 \
  --stack-name rds-lab-php-app-stack
```

```bash
aws cloudformation wait stack-delete-complete \
  --region us-east-1 \
  --stack-name rds-lab-php-app-stack
```