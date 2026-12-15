pipeline {
    agent any

    options {
        disableConcurrentBuilds()
    }

    parameters {
        choice(name: 'ACTION', choices: ['validate', 'plan', 'apply'], description: 'Terraform action for the application infrastructure')
    }

    environment {
        TF_IN_AUTOMATION = 'true'
    }

    stages {
        stage('Test application') {
            steps {
                sh '''
                    python3 -m venv .jenkins-venv
                    .jenkins-venv/bin/python -m pip install -r requirements.txt -r deploy/requirements.txt
                    .jenkins-venv/bin/python -m unittest discover -s tests -v
                '''
            }
        }

        stage('Validate infrastructure') {
            steps {
                sh '''
                    terraform -chdir=infra/jenkins fmt -check -recursive
                    terraform -chdir=infra/jenkins init -backend=false -input=false -lockfile=readonly
                    terraform -chdir=infra/jenkins validate
                    terraform -chdir=infra/app fmt -check -recursive
                    terraform -chdir=infra/app init -backend=false -input=false -lockfile=readonly
                    terraform -chdir=infra/app validate
                    terraform -chdir=infra/app test
                    bash -n infra/jenkins/install-jenkins.sh
                    bash -n infra/app/install-prerequisites.sh
                '''
            }
        }

        stage('Plan application infrastructure') {
            when {
                expression { params.ACTION != 'validate' }
            }
            steps {
                withCredentials([file(credentialsId: 'terraform-backend-config', variable: 'BACKEND_CONFIG')]) {
                    dir('infra/app') {
                        sh '''
                            terraform init -reconfigure -input=false -lockfile=readonly -backend-config="$BACKEND_CONFIG"
                            export TF_VAR_app_revision="$(git rev-parse HEAD)"
                            terraform plan -input=false -out=jenkins.tfplan
                        '''
                    }
                }
            }
        }

        stage('Approve apply') {
            when {
                expression { params.ACTION == 'apply' }
            }
            steps {
                timeout(time: 30, unit: 'MINUTES') {
                    input message: 'Apply the reviewed application infrastructure plan?', ok: 'Apply'
                }
            }
        }

        stage('Apply application infrastructure') {
            when {
                expression { params.ACTION == 'apply' }
            }
            steps {
                dir('infra/app') {
                    sh 'terraform apply -input=false jenkins.tfplan'
                }
            }
        }
    }

    post {
        always {
            dir('infra/app') {
                sh 'rm -f -- jenkins.tfplan'
            }
        }
    }
}