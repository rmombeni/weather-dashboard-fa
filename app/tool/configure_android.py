#!/usr/bin/env python3
"""Apply the Android release configuration to a freshly scaffolded project.

The repository intentionally does not commit the generated `android/` folder.
CI runs `flutter create` and then this script to add:

* the final application id / namespace (`weather.timit.ir`)
* a modern, store-compliant min/target SDK
* compressed native libraries and resource shrinking for smaller APKs
* a release signing config backed by `android/key.properties`
* a safe fallback to the debug key for local builds

Run it from the repository root after scaffolding:

    python3 app/tool/configure_android.py
"""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
GRADLE = ROOT / "app" / "android" / "app" / "build.gradle.kts"

IMPORTS = "import java.io.FileInputStream\nimport java.util.Properties\n\n"

SIGNING = """
    signingConfigs {
        create("release") {
            val keystoreProperties = Properties()
            val keystorePropertiesFile = rootProject.file("key.properties")
            if (keystorePropertiesFile.exists()) {
                keystoreProperties.load(FileInputStream(keystorePropertiesFile))
            }
            if (keystoreProperties.containsKey("storeFile")) {
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
            }
        }
    }
"""


def main() -> None:
    if not GRADLE.exists():
        raise SystemExit(
            f"{GRADLE} was not found. Run `flutter create --platforms=android ...` first."
        )

    source = GRADLE.read_text(encoding="utf-8")
    if "import java.util.Properties" not in source:
        source = IMPORTS + source

    source = re.sub(
        r'namespace = "[^"]+"',
        'namespace = "weather.timit.ir"',
        source,
    )
    source = re.sub(
        r'applicationId = "[^"]+"',
        'applicationId = "weather.timit.ir"',
        source,
    )

    source = source.replace(
        "compileSdk = flutter.compileSdkVersion",
        "compileSdk = maxOf(flutter.compileSdkVersion, 35)",
    )
    source = source.replace(
        "minSdk = flutter.minSdkVersion",
        "minSdk = 24",
    )
    source = source.replace(
        "targetSdk = flutter.targetSdkVersion",
        "targetSdk = 35",
    )

    if "androidx.core:core-ktx" not in source:
        if "dependencies {" in source:
            source = source.replace(
                "dependencies {",
                "dependencies {\n    implementation(\"androidx.core:core-ktx:1.13.1\")",
                1,
            )
        else:
            source += (
                "\ndependencies {\n"
                "    implementation(\"androidx.core:core-ktx:1.13.1\")\n"
                "}\n"
            )

    if "useLegacyPackaging" not in source:
        source = source.replace(
            "    buildTypes {",
            "    packaging {\n"
            "        jniLibs {\n"
            "            useLegacyPackaging = true\n"
            "        }\n"
            "    }\n\n"
            "    buildTypes {",
            1,
        )

    if "signingConfigs {" not in source:
        if "    buildTypes {" not in source:
            raise SystemExit("Could not find buildTypes in build.gradle.kts")
        source = source.replace(
            "    buildTypes {",
            SIGNING + "\n    buildTypes {",
            1,
        )

    source = source.replace(
        'signingConfig = signingConfigs.getByName("debug")',
        'signingConfig = if (rootProject.file("key.properties").exists()) '
        'signingConfigs.getByName("release") else signingConfigs.getByName("debug")',
    )

    if "isShrinkResources" not in source:
        source = source.replace(
            "signingConfig = if (rootProject.file(\"key.properties\").exists())",
            "isMinifyEnabled = true\n"
            "            isShrinkResources = true\n"
            "            signingConfig = if (rootProject.file(\"key.properties\").exists())",
            1,
        )

    GRADLE.write_text(source, encoding="utf-8")
    print("configured", GRADLE.relative_to(ROOT))


if __name__ == "__main__":
    main()
