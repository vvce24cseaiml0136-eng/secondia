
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
                bat '''
                    docker build ^
                    -t sushmitha416/secondia:%BUILD_NUMBER% ^
                    -t sushmitha416/secondia:latest .
                '''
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

                        $tempFile = Join-Path $env:TEMP "docker-login-token-$env:BUILD_NUMBER.txt"

                        try {
                            [System.IO.File]::WriteAllText(
                                $tempFile,
                                $token,
                                [System.Text.Encoding]::ASCII
                            )

                            $command = 'docker login -u "' + $username +
                                       '" --password-stdin < "' + $tempFile + '"'

                            cmd.exe /c $command

                            if ($LASTEXITCODE -ne 0) {
                                throw "DockerHub login failed. Check Jenkins credentials."
                            }

                            Write-Host "DockerHub login successful."
                        }
                        finally {
                            if (Test-Path $tempFile) {
                                Remove-Item $tempFile -Force
                            }
                        }
                    '''

                    bat '''
                        docker push %DOCKERHUB_USERNAME%/secondia:%BUILD_NUMBER%
                        docker push %DOCKERHUB_USERNAME%/secondia:latest
                        docker logout
                    '''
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
