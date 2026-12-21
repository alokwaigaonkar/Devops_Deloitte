// Day 2 fallback for a t2.micro CI host: same stages as jenkins/06, but
// SonarQube Cloud instead of a SonarQube server, and S3 instead of Artifactory.
pipeline {
  agent { label 'linux-lab' }
  parameters {
    string(name: 'OWNER', defaultValue: '', description: 'Your unique id (artifact name and SonarQube Cloud project key)')
    string(name: 'SONAR_ORG', defaultValue: '', description: 'Your SonarQube Cloud organization key')
    string(name: 'ARTIFACT_BUCKET', defaultValue: '', description: 'S3 bucket for artifacts (your state bucket works)')
  }
  options {
    timestamps()
    timeout(time: 30, unit: 'MINUTES')
    disableConcurrentBuilds()
  }
  environment {
    ARTIFACT = "sre-lab-${params.OWNER}-${env.BUILD_NUMBER}.tar.gz"
    SONAR_SCANNER_OPTS = '-Xmx512m'
  }
  stages {
    stage('Check inputs') {
      steps {
        sh '[ -n "$OWNER" ] && [ -n "$SONAR_ORG" ] && [ -n "$ARTIFACT_BUCKET" ] || { echo "Fill OWNER, SONAR_ORG and ARTIFACT_BUCKET"; exit 1; }'
        sh 'free -m'
      }
    }
    stage('Test') {
      steps {
        sh 'python3 -m venv .venv && .venv/bin/pip install -q -r requirements.txt coverage'
        sh '.venv/bin/coverage run -m unittest -v && .venv/bin/coverage xml'
      }
    }
    stage('Quality (SonarQube Cloud)') {
      steps {
        withCredentials([string(credentialsId: 'sonarcloud-token', variable: 'SONAR_TOKEN')]) {
          sh '''
            sonar-scanner \
              -Dsonar.host.url=https://sonarcloud.io \
              -Dsonar.organization="$SONAR_ORG" \
              -Dsonar.projectKey="${SONAR_ORG}_sre-lab-${OWNER}" \
              -Dsonar.projectName="sre-lab-${OWNER}" \
              -Dsonar.qualitygate.wait=true \
              -Dsonar.qualitygate.timeout=300
          '''
        }
      }
    }
    stage('Security') {
      steps {
        sh 'trivy fs --scanners vuln,secret,misconfig --severity HIGH,CRITICAL --exit-code 1 .'
      }
    }
    stage('Package') {
      steps {
        sh 'tar -czf "$ARTIFACT" app.py requirements.txt Dockerfile && sha256sum "$ARTIFACT" | tee "$ARTIFACT.sha256"'
        archiveArtifacts artifacts: 'sre-lab-*.tar.gz*', fingerprint: true
      }
    }
    stage('Publish to S3') {
      steps {
        sh 'aws s3 cp "$ARTIFACT" "s3://$ARTIFACT_BUCKET/artifacts/dev/$ARTIFACT"'
        sh 'aws s3 cp "$ARTIFACT.sha256" "s3://$ARTIFACT_BUCKET/artifacts/dev/$ARTIFACT.sha256"'
      }
    }
    stage('Promote') {
      steps {
        sh '''
          aws s3 cp "s3://$ARTIFACT_BUCKET/artifacts/dev/$ARTIFACT" "s3://$ARTIFACT_BUCKET/artifacts/release/$ARTIFACT"
          aws s3 cp "s3://$ARTIFACT_BUCKET/artifacts/release/$ARTIFACT" promoted.tar.gz
          [ "$(sha256sum < promoted.tar.gz | cut -d' ' -f1)" = "$(cut -d' ' -f1 "$ARTIFACT.sha256")" ] && echo "Promoted: same checksum"
        '''
      }
    }
  }
  post {
    always { deleteDir() }
  }
}
