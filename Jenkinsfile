pipeline {
    agent any
    tools { maven '3.9.11' }
    stages {
        stage('Checkout Source Code') {
            steps { checkout scm }
        }
        stage('Build JAR') {
            steps { sh 'mvn clean package -DskipTests' }
        }
        stage('Archive JAR') {
            steps { archiveArtifacts artifacts: 'target/*.jar', fingerprint: true }
        }
        stage('Push JAR to Nexus') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'nexus-credentials',
                    usernameVariable: 'NEXUS_USER', passwordVariable: 'NEXUS_PASSWORD')]) {
                    writeFile file: 'nexus-settings.xml', text: """<settings><servers>
<server><id>nexus-releases</id><username>${NEXUS_USER}</username><password>${NEXUS_PASSWORD}</password></server>
<server><id>nexus-snapshots</id><username>${NEXUS_USER}</username><password>${NEXUS_PASSWORD}</password></server>
</servers></settings>"""
                    sh 'mvn deploy -DskipTests -s nexus-settings.xml'
                }
            }
        }
    }
    post { always { sh 'rm -f nexus-settings.xml' } }
}
