# task-manager-infra

Task Manager API 인프라 설정 레포지토리

```
task-manager-infra/
├── docker-compose/     # 로컬 개발환경
├── k8s/                # Kubernetes 매니페스트 (Phase 3)
└── helm/               # Helm Chart (Phase 4)
```

---

## Phase 2 : Docker Compose (로컬 개발)

```bash
cd docker-compose

# .env 파일 준비 (.env.example 복사)
cp .env.example .env

# 이미지 빌드 및 전체 실행
docker-compose up --build

# 백그라운드 실행
docker-compose up -d --build

# 로그 확인
docker-compose logs -f app

# 컨테이너 상태 확인
docker-compose ps

# 중지
docker-compose down

# 볼륨까지 삭제 (DB 초기화)
docker-compose down -v
```

---

## Phase 3 : Kubernetes

### 전제 조건

- Docker Desktop Kubernetes 활성화
- 로컬 이미지 빌드 완료

```bash
# 앱 repo에서 이미지 빌드
cd ../../demo/demo
docker build -t task-manager:latest .
```

### 배포

```bash
# 스크립트로 한번에 배포 (task-manager-infra 루트에서 실행)
bash k8s/deploy.sh

# 또는 순서대로 직접 실행
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/postgres/
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secret.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/hpa.yaml
```

### 상태 확인

```bash
# 전체 리소스 확인
kubectl get all -n task-manager

# Pod 로그 확인
kubectl logs -f deployment/task-manager -n task-manager

# Pod 상세 확인 (probe 상태 등)
kubectl describe pod -n task-manager

# HPA 확인
kubectl get hpa -n task-manager

# 접근 테스트 (NodePort 30850)
curl http://localhost:30850/api/tasks
curl http://localhost:30850/actuator/health
```

### 전체 삭제

```bash
kubectl delete namespace task-manager
```

---

## Phase 4 : Helm

### 전제 조건

```bash
helm version
```

### 명령어

```bash
# Chart 문법 검증
helm lint helm/task-manager

# 렌더링 미리보기 (배포 안 함)
helm template task-manager helm/task-manager -f helm/task-manager/values-dev.yaml

# dev 환경 배포
helm install task-manager helm/task-manager -f helm/task-manager/values-dev.yaml

# 배포 상태 확인
helm status task-manager
kubectl get all -n task-manager

# 업그레이드 (코드 변경 후)
helm upgrade task-manager helm/task-manager -f helm/task-manager/values-dev.yaml

# 배포 이력 확인
helm history task-manager

# 롤백 (1번 revision으로)
helm rollback task-manager 1

# 삭제
helm uninstall task-manager
```

---

## API 엔드포인트

| Method | URL | 설명 |
|--------|-----|------|
| GET | /api/tasks | 전체 조회 |
| GET | /api/tasks/{id} | 단건 조회 |
| POST | /api/tasks | 생성 |
| PUT | /api/tasks/{id} | 수정 |
| DELETE | /api/tasks/{id} | 삭제 |
| GET | /actuator/health | 헬스체크 |
