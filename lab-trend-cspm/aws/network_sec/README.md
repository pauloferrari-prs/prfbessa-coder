## Passo a Passo Preparação AWS: Network + Security

### 1) VPC

Nesse caso utilizaremos AWS Cloudformation para fazer o Deploy da VPC: 

1. Abrir o path: `./lab-trend-cspm/aws/network_sec/vpc`
2. Testar a conexão do AWS CLI com a sua conta: `aws sts get-caller-identity`
   - Caso dê falha, fazer o login rodando o comando: `aws login`
3. Preparando o script para execução (Permissão): `chmod +x deploy-lab-trend-cspm-vpc.sh`
4. Rodar o Script: `./deploy-lab-trend-cspm-vpc.sh`
5. Acompanhar a criação no terminal (Output) ou no Painel do Cloudformation na AWS:

![STACK VPC](../../medias_repo/VPC_CF_STACK.png)

<br>

6. Quando o script finalizar com sucesso, aparecerá essa tela do Describe Stack:

<br>

![STACK VPC DONE](../../medias_repo/VPC_CREATE_OK_CF.png)
![STACK VPC DONE](../../medias_repo/VPC_CREATE_OK_CF_2.png)

<br>

#### Observação Rollback AWS Cloudformation Stack:

Se ocorrer algum erro na stack de Cloudformation, recomendo excluir a stack para melhor controle das stacks e acompanhamento.
Nesse caso esperar finalizar o Rollback da Stack, depois de finalizado rodar os comando a seguir:

```bash
aws cloudformation delete-stack \
  --region us-east-1 \
  --stack-name lab-trend-cspm-network
```

```bash
aws cloudformation wait stack-delete-complete \
  --region us-east-1 \
  --stack-name lab-trend-cspm-network
```

<br> 

---

### 2) Security Group

Nesse caso utilizaremos AWS Cloudformation para fazer o Deploy do SG: 

1. Abrir o path: `./lab-trend-cspm/aws/network_sec/sg`
2. Testar a conexão do AWS CLI com a sua conta: `aws sts get-caller-identity`
   - Caso dê falha, fazer o login rodando o comando: `aws login`
3. Preparando o script para execução (Permissão): `chmod +x deploy-lab-trend-cspm-sg.sh`
4. Declare a variável no seu terminal a seguir: `export ADMIN_CIDR="$(curl -s https://checkip.amazonaws.com)/32"`
5. Rodar o Script: `./deploy-lab-trend-cspm-sg.sh`
6. Acompanhar a criação no terminal (Output) ou no Painel do Cloudformation na AWS:

![alt text](../../medias_repo/SG_CF_STACK.png)

<br>

7. Quando o script finalizar com sucesso, aparecerá essa tela do Describe Stack:

<br>

![alt text](../../medias_repo/SG_CREATE_OK_CF_1.png)
![alt text](../../medias_repo/SG_CREATE_OK_CF_2.png)

#### Observação Rollback AWS Cloudformation Stack:

Se ocorrer algum erro na stack de Cloudformation, recomendo excluir a stack para melhor controle das stacks e acompanhamento.
Nesse caso esperar finalizar o Rollback da Stack, depois de finalizado rodar os comando a seguir:

```bash
aws cloudformation delete-stack \
  --region us-east-1 \
  --stack-name lab-trend-cspm-sg
```

```bash
aws cloudformation wait stack-delete-complete \
  --region us-east-1 \
  --stack-name lab-trend-cspm-sg
```