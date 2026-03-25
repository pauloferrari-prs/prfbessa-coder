## Passo a Passo Preparação AWS: EC2

### 0) Pré-Requisito

1. Criar uma chave (KeyPair) Default para acesso a VM: (https://us-east-1.console.aws.amazon.com/ec2/home?region=us-east-1#CreateKeyPair:)
2. Name: `ec2_key_access`
3. Key pair type: `RSA ou ED25519`
4. Private key file format: `.pem`
5. Guardar essa chave, pois a mesma será utilizada para acessarmos o instância EC2 que iremos criar
6. Já adicione a permissão correta para a chave (necessário para acessar a EC2): `chmod 400 ec2_key_access.pem`

---

### 1) EC2

Nesse caso utilizaremos AWS Cloudformation para fazer o Deploy da EC2: 

1. Abrir o path: `./lab-trend-cspm/aws/ec2`
2. Testar a conexão do AWS CLI com a sua conta: `aws sts get-caller-identity`
   - Caso dê falha, fazer o login rodando o comando: `aws login`
3. Preparando o script para execução (Permissão): `chmod +x deploy-ec2-lab-php-app.sh`
4. Rodar o Script: `./deploy-ec2-lab-php-app.sh`
5. Acompanhar a criação no terminal (Output) ou no Painel do Cloudformation na AWS:

![alt text](../../medias_repo/EC2_CF_STACK.png)

<br>

6. Quando o script finalizar com sucesso, aparecerá essa tela do Describe Stack:

![alt text](../../medias_repo/EC2_CREATE_OK_CF_1.png)
![alt text](../../medias_repo/EC2_CREATE_OK_CF_2.png)

7. Como a instância é criada com IP Público Dinâmico, criar um Elatic IP para a mesma e associar na instância: (https://us-east-1.console.aws.amazon.com/ec2/home?region=us-east-1#Addresses:)
    - a. Allocate Elastic IP address > Allocate
    - b. Selecionar o IP Criado e clicar em Actions > Associate Elastic IP address
    - c. Resource Type: Instance > Selecionar a Instância EC2 criada no meu caso foi a i-0299c8559f71aa443
    - d. Private IP address: No meu caso ficou esse aqui 10.10.0.37
    - e. Confirmar clicando em Associate

<br>

---

### 2) Preparando Instância EC2 - Instalação Docker

Vamos inicialmente instalar o docker para subir nosso container (Aplicação PHP)

1. Acessar a instância pelo IP público, usando a chave ssh (key pair) que criamos: `ssh -i "ec2_key_access.pem" ubuntu@ec2-52-21-165-111.compute-1.amazonaws.com`
2. Instalar Dependências + Repo Oficial Docker:

```bash
sudo apt update
sudo apt install ca-certificates curl

sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update
```

3. Instalar Docker Engine + CLI + plugins (Buildx e Compose)

```bash
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

4. Validar se o Docker está rodando

```bash
sudo systemctl status docker
sudo systemctl start docker
```

5. Check — Ver versão do Docker

```bash
docker --version
```

6. Check — Ver versão do Docker Compose

```bash
docker compose version
```

7. Hello World — Rodar o container de teste

```bash
sudo docker run hello-world
```

8. Rodar Docker sem SUDO (Super User)

```bash
sudo groupadd docker
sudo usermod -aG docker $USER
newgrp docker
```

9. Testar comandos docker sem SUDO

```bash
docker run hello-world
docker ps -a
```

10. Habilitar Docker no boot

```bash
sudo systemctl enable docker.service
sudo systemctl enable containerd.service
```

<br>

---

### 2) Preparando Instância EC2 - Deploy Aplicação PHP no Docker

Agora vamos subir a aplicação PHP no Docker e expor a mesma nessa URL: labec2php.skynalytix.com.br

1. Clonar o repo: git clone `https://github.com/pauloferrari-prs/prfbessa-coder.git`
2. Abrir página do deploy aplicação PHP (Docker): `cd /home/ubuntu/prfbessa-coder/lab-trend-cspm/aws/ec2/labec2php`
3. Criar arquivo **/.env** : `nano .env`

```text
DB_HOST=db-lab-php-app-ec2.c8r6eyuucvi8.us-east-1.rds.amazonaws.com
DB_PORT=3306
DB_DATABASE=agenda_db
DB_USERNAME=admin
DB_PASSWORD=SUA_SENHA
```

4. Criar rede Docker: Essa rede permitirá a comunicação entre os containers `docker network create agenda-net`
5. Build da imagem PHP: `docker build -t agenda-php-fpm:1.0 -f php/Dockerfile .`
6. Build da imagem Nginx: `docker build -t agenda-nginx:1.0 -f nginx/Dockerfile .` 
7. Iniciando o Banco (Rodar uma vez só):
- a.: sudo apt install -y mysql-client
- b.Criar o DB no banco 

```bash
mysql -h db-lab-php-app-ec2.c8r6eyuucvi8.us-east-1.rds.amazonaws.com \
  -P 3306 \
  -u admin \
  -p \
  -e "CREATE DATABASE IF NOT EXISTS agenda_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
```
- c.Rodar o script DB init no banco:

```bash
mysql -h db-lab-php-app-ec2.c8r6eyuucvi8.us-east-1.rds.amazonaws.com \
  -P 3306 \
  -u admin \
  -p \
  agenda_db < schema.sql
```

- d. Validar se criou a tabela:

```bash
mysql -h db-lab-php-app-ec2.c8r6eyuucvi8.us-east-1.rds.amazonaws.com \
  -P 3306 \
  -u admin \
  -p \
  -e "USE agenda_db; SHOW TABLES;"
```

8. Run do PHP apontando para o RDS:

```bash
docker run -d \
  --name agenda-php \
  --network agenda-net \
  --env-file .env \
  agenda-php-fpm:1.0
```

9. Subir o Nginx publicando na porta 80:
```bash
docker run -d \
  --name agenda-nginx \
  --network agenda-net \
  -p 80:80 \
  agenda-nginx:1.0
```

10. Teste local na EC2: `curl http://localhost`
11. Dando certo já da para publicar na sua CDN (A minha é Cloudflare): Meu exemplo é `labec2php.skynalytix.com.br -> 54.196.102.230 (IP PUBLICO EC2)`
12. Acessar pela URL: (https://labec2php.skynalytix.com.br)

