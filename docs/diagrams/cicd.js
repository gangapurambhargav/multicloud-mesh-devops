window.cicdDiagram = `
sequenceDiagram
  participant Dev as Developer
  participant Git as GitHub
  participant CI as Jenkins
  participant SQ as SonarQube
  participant REG as Container Registry
  participant EKS as EKS
  participant GKE as GKE

  Dev->>Git: Push PR/Commit
  Git->>CI: Webhook triggers pipeline
  CI->>SQ: Static analysis and quality gate
  CI->>CI: Unit/Integration tests
  CI->>REG: Build + push Docker image
  CI->>EKS: Deploy to staging (AWS)
  CI->>GKE: Deploy to staging (GCP)
  CI->>CI: Blue/Green check & smoke tests
  CI->>EKS: Promote to prod
  CI->>GKE: Promote to prod
`;

