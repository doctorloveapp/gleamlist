import java.nio.file.Files
import java.nio.file.Path
import java.security.KeyStore
import java.security.MessageDigest
import java.security.PrivateKey
import java.security.cert.X509Certificate
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

data class GleamlistReleaseIdentity(val store: File, val fingerprint: String)

val gleamlistAlias = "gleamlist-release"
val gleamlistFirstReleaseCertificate = "be9e2e20abd559e891a37de4baa8514c8dccf329b0959eb6cadfb2a7d8c5976a"
val gleamlistPassword = providers.environmentVariable("GLEAMLIST_SIGNING_PASSWORD").orNull
val gleamlistIdentity = runCatching {
    val workspace = rootProject.projectDir.parentFile.toPath().toRealPath()

    fun dedicatedFile(path: String?, name: String): Path {
        val source = Path.of(requireNotNull(path))
        require(source.isAbsolute && source.fileName.toString() == name)
        val real = source.toRealPath()
        require(real.fileName.toString() == name && Files.isRegularFile(real))
        require(generateSequence(real) { it.parent }.none { Files.isSameFile(it, workspace) })
        return real
    }

    val config = dedicatedFile(
        providers.environmentVariable("GLEAMLIST_SIGNING_PROPERTIES").orNull,
        "gleamlist-signing.properties",
    )
    val properties = Properties().apply {
        Files.newBufferedReader(config, Charsets.UTF_8).use { load(it) }
    }
    val fingerprint = requireNotNull(properties.getProperty("certificateSha256"))
        .replace(":", "").lowercase()
    require(fingerprint == gleamlistFirstReleaseCertificate)
    require(properties.getProperty("keyAlias") == gleamlistAlias)
    GleamlistReleaseIdentity(
        dedicatedFile(properties.getProperty("storeFile"), "gleamlist-release.p12").toFile(),
        fingerprint,
    )
}.getOrNull()

val verifyGleamlistReleaseSigning = tasks.register("verifyGleamlistReleaseSigning") {
    doLast {
        val identity = gleamlistIdentity
        val password = gleamlistPassword?.takeIf { it.isNotEmpty() }?.toCharArray()
        if (identity == null || password == null) {
            throw GradleException("FIRMA_RELEASE: usa la chiave dedicata e configura -SaveSigningCredential.")
        }
        try {
            val keyStore = KeyStore.getInstance("PKCS12")
            identity.store.inputStream().use { keyStore.load(it, password) }
            val certificate = keyStore.getCertificate(gleamlistAlias) as X509Certificate
            certificate.checkValidity()
            check(keyStore.getKey(gleamlistAlias, password) is PrivateKey)
            val fingerprint = MessageDigest.getInstance("SHA-256").digest(certificate.encoded)
                .joinToString("") { "%02x".format(it) }
            check(fingerprint == identity.fingerprint)
        } catch (_: Exception) {
            throw GradleException("FIRMA_RELEASE: credenziale, chiave privata o certificato non valido. Verifica -SaveSigningCredential.")
        } finally {
            password.fill('\u0000')
        }
    }
}

android {
    namespace = "com.danilo.gleamlist"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.danilo.gleamlist"
        minSdk = 24
        targetSdk = 37
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    if (providers.gradleProperty("gleamlistDevNetworking").orNull == "true") {
        sourceSets.getByName("debug").manifest.srcFile("src/dev/AndroidManifest.xml")
    }

    signingConfigs {
        create("gleamlistRelease") {
            storeType = "PKCS12"
            storeFile = gleamlistIdentity?.store
            storePassword = gleamlistPassword
            keyAlias = gleamlistAlias
            keyPassword = gleamlistPassword
        }
    }
    buildTypes.named("release") {
        signingConfig = signingConfigs.getByName("gleamlistRelease")
    }
}

tasks.matching {
    it.name in setOf(
        "validateSigningRelease", "packageRelease", "packageReleaseBundle",
        "signReleaseBundle", "assembleRelease", "bundleRelease",
    )
}.configureEach { dependsOn(verifyGleamlistReleaseSigning) }

dependencies {
    implementation("cz.adaptech.tesseract4android:tesseract4android:4.9.0")
}

flutter {
    source = "../.."
}
