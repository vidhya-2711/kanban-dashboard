
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'vidhya2711/kanban-dashboard'
        IMAGE_TAG = "build-${BUILD_NUMBER}"
    }

    stages {
        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build -t ${IMAGE_NAME}:${IMAGE_TAG} .
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-creds',
                    usernameVariable: 'DOCKERHUB_USER',
                    passwordVariable: 'DOCKERHUB_TOKEN'
                )]) {
                    sh '''
                        set +x
                        echo "$DOCKERHUB_TOKEN" | docker login \
                            -u "$DOCKERHUB_USER" --password-stdin
                        docker push ${IMAGE_NAME}:${IMAGE_TAG}
                        docker logout
                    '''
                }
            }
        }

        stage('Deploy to EC2') {
            steps {
                sh '''
                    set -e

                    echo "Pulling latest image..."
                    docker pull ${IMAGE_NAME}:${IMAGE_TAG}

                    OLD_IMAGE=$(docker inspect \
                      --format='{{.Config.Image}}' kanban-app 2>/dev/null || true)

                    echo "Stopping previous application..."
                    docker rm -f kanban-app 2>/dev/null || true

                    echo "Starting new application..."
                    if ! docker run -d \
                      --name kanban-app \
                      --restart unless-stopped \
                      -p 8081:8080 \
                      ${IMAGE_NAME}:${IMAGE_TAG}; then

                        echo "Deployment failed. Rolling back..."
                        if [ -n "$OLD_IMAGE" ]; then
                            docker run -d \
                              --name kanban-app \
                              --restart unless-stopped \
                              -p 8081:8080 \
                              "$OLD_IMAGE"
                        fi
                        exit 1
                    fi

                    echo "Checking application health..."
                    HEALTHY=false

                    for i in $(seq 1 20); do
                        if curl -fsS http://127.0.0.1:8081/ >/dev/null; then
                            HEALTHY=true
                            break
                        fi
                        sleep 3
                    done

                    if [ "$HEALTHY" != "true" ]; then
                        echo "Health check failed. Rolling back..."
                        docker rm -f kanban-app || true

                        if [ -n "$OLD_IMAGE" ]; then
                            docker run -d \
                              --name kanban-app \
                              --restart unless-stopped \
                              -p 8081:8080 \
                              "$OLD_IMAGE"
                        fi

                        exit 1
                    fi

                    echo "Application deployed successfully!"
                '''
            }
        }
    }

    post {
        success {
            echo 'CI/CD pipeline completed successfully!'
        }
        failure {
            echo 'Pipeline failed. Check the console output.'
        }
    }
}
