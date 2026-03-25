## LAB para estudo da Ferramenta Trend CSPM (Cloud Security Posture Management)

### 1) Criar Ambiente Cloud (AWS e Azure)

- Criar recursos aleatórios na AWS e Azure (Para testarmos a integração da ferramenta Trend CSPM em MultiCloud)
    - AWS: Network (Acesso das aplicações devem ser externos);
    - AWS: EC2 (Com docker instalado servindo uma aplicação php);
    - AWS: RDS (Banco para a aplicação php);
    - AWS: ECR (Criar Container Registry da AWS para servir as imagens);
    - AWS: EKS (Com 2 aplicações nginx servindo site público estático);
    - Azure: Azure Database for MySQL (Banco para a aplicação php);
    - Azure: AZR (Criar Container Registry da Azure para servir as imagens);
    - Azure: Virtual Machine (Com docker instalado servindo uma aplicação php);
    - Azure: AKS (Aproveitar o EKS do Wazuh e adicionar 2 aplicações nginx servindo site público estático);
    - Azure: Network (Acesso das aplicações devem ser externos);

- Criar Cluster AKS (Para adicionarmos o Wazuh);

### 2) Integrar a ferramenta Trend Micro CSPM na AWS e Azure (Criar conta Trial)

- Explorar Dashboards
- Explorar Relatórios
- Explorar Alertas


### STOP AMBIENTE:

- EC2:

```bash
aws ec2 stop-instances \
  --instance-ids i-0299c8559f71aa443 \
  --region us-east-1
```

- RDS:

```bash
aws rds stop-db-instance \
  --db-instance-identifier db-lab-php-app-ec2 \
  --region us-east-1
```

### START AMBIENTE:

- EC2:

```bash
aws ec2 start-instances \
  --instance-ids i-0299c8559f71aa443 \
  --region us-east-1
```

- RDS:

```bash
aws rds start-db-instance \
  --db-instance-identifier db-lab-php-app-ec2 \
  --region us-east-1
```