allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// ── AGP 8 compatibility shim for unmaintained plugins ─────────────────────────
// Some old Flutter plugins (e.g. on_audio_query_android) omit settings that Android
// Gradle Plugin 8+ requires / validates:
//   1. `namespace`  -> injected from the plugin's AndroidManifest `package`.
//   2. JVM target   -> Java defaults to 11 while Kotlin defaults to the build JDK,
//      which AGP 8 flags as "Inconsistent JVM-target compatibility". We align both to 17.
//   3. compileSdk   -> the plugin compiles against android-33 but its transitive androidx
//      deps require 34+ (checkDebugAarMetadata). We bump it to 36.
// Applied in afterEvaluate so it runs AFTER the plugin's own android { ... } block (which
// would otherwise override our values). Guarded by !state.executed because evaluationDependsOn
// evaluates :app during root configuration and registering afterEvaluate on an already-evaluated
// project throws. Reflection keeps us free of AGP / Kotlin types on the root classpath.
subprojects {
    if (!project.state.executed) {
        afterEvaluate {
            val android = extensions.findByName("android") ?: return@afterEvaluate
            try {
                // 1) namespace
                val getNamespace = android.javaClass.getMethod("getNamespace")
                val current = getNamespace.invoke(android) as? String
                if (current.isNullOrEmpty()) {
                    var pkg: String? = null
                    val manifest = file("src/main/AndroidManifest.xml")
                    if (manifest.exists()) {
                        pkg = Regex("package=\"([^\"]+)\"").find(manifest.readText())?.groupValues?.get(1)
                    }
                    if (pkg.isNullOrEmpty()) {
                        pkg = project.group?.toString()?.takeIf { it.isNotEmpty() }
                    }
                    if (!pkg.isNullOrEmpty()) {
                        android.javaClass.getMethod("setNamespace", String::class.java).invoke(android, pkg)
                    }
                }
            } catch (_: Exception) {
            }
            try {
                // 2) Java compileOptions -> 17
                val compileOptions = android.javaClass.getMethod("getCompileOptions").invoke(android)
                val v17 = JavaVersion.valueOf("VERSION_17")
                compileOptions.javaClass
                    .getMethod("setSourceCompatibility", JavaVersion::class.java)
                    .invoke(compileOptions, v17)
                compileOptions.javaClass
                    .getMethod("setTargetCompatibility", JavaVersion::class.java)
                    .invoke(compileOptions, v17)
            } catch (_: Exception) {
            }
            try {
                // 3) compileSdk -> 36 (CommonExtension.compileSdk is Int?, so the setter takes a boxed java.lang.Integer)
                val getCompileSdk = android.javaClass.getMethod("getCompileSdk")
                val currentSdk = (getCompileSdk.invoke(android) as? Int) ?: 0
                if (currentSdk < 36) {
                    android.javaClass
                        .getMethod("setCompileSdk", java.lang.Integer::class.java)
                        .invoke(android, java.lang.Integer.valueOf(36))
                }
            } catch (_: Exception) {
            }
            try {
                // 2b) Kotlin compile tasks -> jvmTarget 17 (match Java)
                tasks.configureEach {
                    if (javaClass.name.contains("KotlinCompile")) {
                        try {
                            val kotlinOptions = javaClass.getMethod("getKotlinOptions").invoke(this)
                            kotlinOptions.javaClass
                                .getMethod("setJvmTarget", String::class.java)
                                .invoke(kotlinOptions, "17")
                        } catch (_: Exception) {
                        }
                    }
                }
            } catch (_: Exception) {
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
