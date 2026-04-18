allprojects {
    repositories {
        google()
        mavenCentral()
        maven("https://jitpack.io")
    }
}

// Keep Android subproject build outputs under the Flutter root `build/` folder.
// This is required so `flutter run` can locate the generated APK reliably.
val flutterRootBuildDir = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(flutterRootBuildDir)

subprojects {
    val flutterSubprojectBuildDir = flutterRootBuildDir.dir(project.name)
    project.layout.buildDirectory.value(flutterSubprojectBuildDir)
}

subprojects {
    afterEvaluate {
        val androidExt = extensions.findByName("android") ?: return@afterEvaluate
        try {
            val getNamespace = androidExt.javaClass.methods.firstOrNull {
                it.name == "getNamespace" && it.parameterCount == 0
            }
            val setNamespace = androidExt.javaClass.methods.firstOrNull {
                it.name == "setNamespace" && it.parameterCount == 1 && it.parameterTypes[0] == String::class.java
            }

            if (getNamespace != null && setNamespace != null) {
                val currentNamespace = getNamespace.invoke(androidExt) as? String
                if (currentNamespace.isNullOrBlank()) {
                    val fallbackNamespace = "com.smart_home_app.${project.name.replace('-', '_')}"
                    setNamespace.invoke(androidExt, fallbackNamespace)
                }
            }
        } catch (_: Throwable) {
            // Ignore modules that do not expose Android namespace APIs.
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
