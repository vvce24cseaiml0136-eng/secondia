
pipeline {
    agent any

    tools {
        jdk 'JDK25'
        maven 'maven3'
    }

    environment {
        SONAR_PROJECT_KEY = 'secondia'
        DOCKER_IMAGE_NAME = 'secondia'
    }

    options {
        timestamps()
    }

    stages {

        stage('GitHub Checkout') {
            steps {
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
                bat 'mvn package -DskipTests'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube-Local') {
                    withCredentials([
                        string(
                            credentialsId: 'sonar-token',
                            variable: 'SONAR_TOKEN'
                        )
                    ]) {
                        bat 'mvn sonar:sonar -Dsonar.projectKey=secondia -Dsonar.projectName=secondia -Dsonar.token=%SONAR_TOKEN%'
                    }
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
                script {
                    withCredentials([
                        usernamePassword(
                            credentialsId: 'dockerhub-credentials',
                            usernameVariable: 'DOCKERHUB_USERNAME',
                            passwordVariable: 'DOCKERHUB_TOKEN'
                        )
                    ]) {
                        bat 'docker build -t %DOCKERHUB_USERNAME%/secondia:%BUILD_NUMBER% -t %DOCKERHUB_USERNAME%/secondia:latest .'
                    }
                }
            }
        }

        stage('DockerHub Login and Push') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    bat 'echo %DOCKERHUB_TOKEN% | docker login -u %DOCKERHUB_USERNAME% --password-stdin'

                    bat 'docker push %DOCKERHUB_USERNAME%/secondia:%BUILD_NUMBER%'

                    bat 'docker push %DOCKERHUB_USERNAME%/secondia:latest'

                    bat 'docker logout'
                }
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: Build, SonarQube Analysis and DockerHub Push completed!'
        }

        failure {
            echo 'FAILURE: Please check the Jenkins Console Output.'
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}
