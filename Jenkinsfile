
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

        // 1. GitHub Checkout
        stage('GitHub Checkout') {
            steps {
                checkout scm
            }
        }

        // 2. Maven Clean
        stage('Maven Clean') {
            steps {
                bat 'mvn clean'
            }
        }

        // 3. Maven Build
        stage('Maven Build') {
            steps {
                bat 'mvn compile'
            }
        }

        // 4. Maven Test
        stage('Maven Test') {
            steps {
                bat 'mvn test'
            }
        }

        // 5. Maven Package
        stage('Maven Package') {
            steps {
                bat 'mvn package -DskipTests'
            }
        }

        // 6. SonarQube Analysis
        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube-Local') {
                    withCredentials([
                        string(
                            credentialsId: 'sonar-token',
                            variable: 'SONAR_TOKEN'
                        )
                    ]) {
                        bat '''
                            mvn org.sonarsource.scanner.maven:sonar-maven-plugin:sonar ^
                            -Dsonar.projectKey=secondia ^
                            -Dsonar.projectName=secondia ^
                            -Dsonar.token=%SONAR_TOKEN%
                        '''
                    }
                }
            }
        }

        // 7. Docker Build
        stage('Docker Build') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-new',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    bat '''
                        docker build ^
                        -t %DOCKERHUB_USERNAME%/secondia:%BUILD_NUMBER% ^
                        -t %DOCKERHUB_USERNAME%/secondia:latest .
                    '''
                }
            }
        }

        // 8. DockerHub Login and Push
        stage('DockerHub Login and Push') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-new',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {

                    powershell '''
                        $username = $env:DOCKERHUB_USERNAME.Trim()
                        $token = $env:DOCKERHUB_TOKEN.Trim()

                        Write-Host "DockerHub username: $username"
                        Write-Host "Token received by Jenkins: $($token.Length) characters"

                        $token | docker login -u $username --password-stdin

                        if ($LASTEXITCODE -ne 0) {
                            exit 1
                        }
                    '''

                    bat 'docker push %DOCKERHUB_USERNAME%/secondia:%BUILD_NUMBER%'

                    bat 'docker push %DOCKERHUB_USERNAME%/secondia:latest'

                    bat 'docker logout'
                }
            }
        }
    }

    // Post Build Actions
    post {
        success {
            echo 'SUCCESS: Maven Build, Testing, SonarQube Analysis and DockerHub Push completed!'
        }

        failure {
            echo 'FAILURE: Check the Jenkins Console Output for details.'
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}
