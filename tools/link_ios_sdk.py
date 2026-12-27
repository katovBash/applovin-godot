#!/usr/bin/env python3
"""Link the AppLovin MAX Swift package in Godot 4.7 iOS exports.

Godot 4.7 exports the .gdip native bridge but does not copy its spm_packages
entry into the Xcode project. Add the package product to the app target.
"""

import pathlib
import sys


PACKAGE = "A4A73D617A92000000000001"
PRODUCT = "A4A73D617A92000000000002"
BUILD_FILE = "A4A73D617A92000000000003"
URL = "https://github.com/AppLovin/AppLovin-MAX-Swift-Package.git"
VERSION = "13.6.4"


def insert_once(text: str, needle: str, replacement: str) -> str:
    if text.count(needle) != 1:
        raise ValueError(f"Expected exactly one Xcode project anchor: {needle[:70]}")
    return text.replace(needle, replacement, 1)


def configure(path: pathlib.Path) -> None:
    text = path.read_text(encoding="utf-8")
    app_name = path.parent.stem
    if PACKAGE in text:
        return
    text = insert_once(text, "/* End PBXBuildFile section */",
        f"\t\t{BUILD_FILE} /* AppLovinSDK in Frameworks */ = "
        f"{{isa = PBXBuildFile; productRef = {PRODUCT} /* AppLovinSDK */; }};\n"
        "/* End PBXBuildFile section */")
    text = insert_once(text, "/* MoltenVK.xcframework in Frameworks */,",
        f"/* MoltenVK.xcframework in Frameworks */,\n"
        f"\t\t\t\t{BUILD_FILE} /* AppLovinSDK in Frameworks */,")
    text = insert_once(text, f"\t\t\tname = \"{app_name}\";\n\t\t\tproductName = \"{app_name}\";",
        f"\t\t\tname = \"{app_name}\";\n"
        f"\t\t\tpackageProductDependencies = (\n\t\t\t\t{PRODUCT} /* AppLovinSDK */,\n\t\t\t);\n"
        f"\t\t\tproductName = \"{app_name}\";")
    text = insert_once(text, "\t\t\tproductRefGroup = D0BCFE3518AEBDA2004A7AAE /* Products */;",
        f"\t\t\tpackageReferences = (\n\t\t\t\t{PACKAGE} /* AppLovin MAX */,\n\t\t\t);\n"
        f"\t\t\tproductRefGroup = D0BCFE3518AEBDA2004A7AAE /* Products */;")
    text = insert_once(text, "\n\t};\n\trootObject = ",
        f"\n/* Begin XCRemoteSwiftPackageReference section */\n"
        f"\t\t{PACKAGE} /* AppLovin MAX */ = {{isa = XCRemoteSwiftPackageReference; "
        f"repositoryURL = \"{URL}\"; requirement = {{kind = exactVersion; version = {VERSION}; }}; }};\n"
        f"/* End XCRemoteSwiftPackageReference section */\n"
        f"/* Begin XCSwiftPackageProductDependency section */\n"
        f"\t\t{PRODUCT} /* AppLovinSDK */ = {{isa = XCSwiftPackageProductDependency; "
        f"package = {PACKAGE} /* AppLovin MAX */; productName = AppLovinSDK; }};\n"
        f"/* End XCSwiftPackageProductDependency section */\n\t}};\n\trootObject = ")
    path.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    configure(pathlib.Path(sys.argv[1]))
