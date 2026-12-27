// pipeline{
//     agent any

//     environment{
//         image_name= "security-demo"
//         image_tag= "${BUILD_NUMBER}"
//     }

//     stages{

//         stage("Code scanning"){
//             steps{
//                 sh 'bandit -r . -f txt -o bandit-report.txt || true'
//                 sh 'cat bandit-report.txt'
//             }
//         }

//         stage("Image building"){
//             steps{
//                 sh 'docker build -t ${image_name}:${image_tag} .'
//             }
//         }

//         stage("Image scanning"){
//             steps{
//                 sh 'trivy image --severity HIGH,CRITICAL -f table -o trivy-report.txt ${image_name}:${image_tag} || true'
//                 sh 'cat trivy-report.txt'
//             }
//         }

//         stage("Deploying secrets"){
//             steps{
//                 withCredentials([string(credentialsId: "app-secret-key", variable: "app_secret")]){
//                     sh 'docker rm -f demo-security || true'
//                     sh 'docker run -d -p 5000:5000 --name demo-security -e App_secret_key="$app_secret" ${image_name}:${image_tag}'
//                 }
//             }
//         }

//     }

//     post{
//         always{
//             archiveArtifacts artifacts: 'bandit-report.txt, trivy-report.txt', allowEmptyArchive: true
//         }
//     }
// }

pipeline{
    agent any

    environment{
        image_name= "security-demo"
        image_tag= "${BUILD_NUMBER}"
        SCANNER= tool 'SonarScanner'
    }

    stages{

        stage("Secret scanning"){
            steps{
                sh 'gitleaks git . --redact --report-format json --report-path gitleaks-report.json -v || true'
                sh 'cat gitleaks-report.json'
            }
        }

        stage("Code scanning"){
            steps{
                sh 'bandit -r . -f txt -o bandit-report.txt || true'
                sh 'cat bandit-report.txt'
            }
        }

        stage("SonarQube analysis"){
            steps{
                withSonarQubeEnv('SonarQube'){
                    sh '${SCANNER}/bin/sonar-scanner -Dsonar.projectKey=security-demo -Dsonar.projectName=security-demo -Dsonar.sources=.'
                }
            }
        }

        stage("Image building"){
            steps{
                sh 'docker build -t ${image_name}:${image_tag} .'
            }
        }

        stage("Image scanning"){
            steps{
                sh 'trivy image --severity HIGH,CRITICAL -f table -o trivy-report.txt ${image_name}:${image_tag} || true'
                sh 'cat trivy-report.txt'
            }
        }

        stage("Deploying secrets"){
            steps{
                withCredentials([string(credentialsId: "app-secret-key", variable: "app_secret")]){
                    sh 'docker rm -f demo-security || true'
                    sh 'docker run -d -p 5000:5000 --name demo-security -e App_secret_key="$app_secret" ${image_name}:${image_tag}'
                }
            }
        }

    }

    post{
        always{
            archiveArtifacts artifacts: 'gitleaks-report.json, bandit-report.txt, trivy-report.txt', allowEmptyArchive: true
        }
    }
}
