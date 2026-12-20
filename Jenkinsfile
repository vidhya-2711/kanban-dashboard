
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'vidhya2711/kanban-dashboard'
        IMAGE_TAG = "build-${BUILD_NUMBER}"
    }

    stages {

        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/Vennilavanguvi/kanban-dashboard.git'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \
                      -t ${IMAGE_NAME}:${IMAGE_TAG} \
                      .
                '''
            }
        }
    }

    post {
        success {
            echo 'Kanban Docker image built successfully!'
        }
        failure {
            echo 'Pipeline failed. Check the console output.'
        }
    }
}
