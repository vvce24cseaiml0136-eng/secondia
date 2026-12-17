
pipeline {
    agent any

    tools {
        jdk 'jdk17'
        maven 'maven3'
    }

    environment {
        DOCKERHUB_REPO = 'sushmitha416/secondia'
    }

    stages {

        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: ''
            }
        }

        stage('Build and Test') {
            steps {
                bat 'mvn clean package'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube-Local') {
                    bat 'mvn org.sonarsource.scanner.maven:sonar-maven-plugin:5.2.0.4988:sonar -Dsonar.projectKey=IA-2 -Dsonar.projectName=secondia'
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                bat "docker build -t ${env.DOCKERHUB_REPO}:latest ."
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-new',
                        usernameVariable: 'DOCKERHUB_USER',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    bat 'echo %DOCKERHUB_TOKEN%| docker login -u %DOCKERHUB_USER% --password-stdin'
                    bat "docker push ${env.DOCKERHUB_REPO}:latest"
                    bat 'docker logout'
                }
            }
        }
    }
}
