
pipeline {

    agent any

    tools {
        jdk 'JDK21'
        maven 'Maven3'
    }

    environment {
        DOCKERHUB_IMAGE = 'your-dockerhub-username/secondia'
    }

    stages {

        stage('GitHub Checkout') {
            steps {
                echo 'Checking out secondia project from GitHub'
                checkout scm
            }
        }

        stage('Maven Clean') {
            steps {
                bat 'mvn clean'
            }
        }

        stage('Maven Build') {
            steps {
                bat 'mvn compile'
            }
        }

        stage('Maven Test') {
            steps {
                bat 'mvn test'
            }
        }

        stage('Maven Package') {
            steps {
                bat 'mvn package'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube') {
                    bat 'mvn sonar:sonar'
                }
            }
        }

        stage('SonarQube Quality Gate') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        stage('Docker Build') {
            steps {
                bat '''
                docker build -t %DOCKERHUB_IMAGE%:%BUILD_NUMBER% .
                docker tag %DOCKERHUB_IMAGE%:%BUILD_NUMBER% %DOCKERHUB_IMAGE%:latest
                '''
            }
        }

        stage('Docker Hub Login and Push') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_TOKEN'
                    )
                ]) {

                    bat '''
                    powershell -NoProfile -NonInteractive -Command "$env:DOCKER_TOKEN | docker login -u $env:DOCKER_USER --password-stdin"

                    docker push %DOCKERHUB_IMAGE%:%BUILD_NUMBER%

                    docker push %DOCKERHUB_IMAGE%:latest

                    docker logout
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: Maven Build, SonarQube Analysis and Docker Hub Push Completed!'
        }

        failure {
            echo 'FAILED: Check Jenkins Console Output for errors.'
        }

        always {
            echo 'secondia CI/CD Pipeline Execution Completed.'
        }
    }
}
