#!/usr/bin/env python3
"""
Fixes two issues in Zavala.xcodeproj/project.pbxproj:
1. Replaces the old ZavalaTests build configurations (0899399E / 0899399F)
   that have inline build settings with xcconfig-backed ones pointing at
   ZavalaTests.xcconfig.
2. Adds a proper XCLocalSwiftPackageReference for VinOutlineKit and wires up
   the two XCSwiftPackageProductDependency entries with a package pointer,
   which Xcode 27 requires to resolve VinOutlineKit's transitive dependencies.

Safe to run multiple times — each change is skipped if already present.
"""

import subprocess
import sys

PBXPROJ = "/Users/roberte3/Developer/Zavala-opensource/Zavala/Zavala.xcodeproj/project.pbxproj"

LOCAL_PKG_ID = "C89B2944BD0B4131AB7023FE"


def check_xcode_not_running():
    result = subprocess.run(["pgrep", "-x", "Xcode"], capture_output=True)
    if result.returncode == 0:
        print("ERROR: Xcode is running. Please quit Xcode before running this script.")
        sys.exit(1)


def apply_fix(content: str, description: str, old: str, new: str) -> str:
    if old not in content:
        if new in content or new.strip() in content:
            print(f"  SKIP  {description} (already applied)")
        else:
            print(f"  ERROR {description} — anchor text not found; inspect the file manually")
            # Show a snippet to help diagnose
            first_line = old.split('\n')[0]
            idx = content.find(first_line)
            if idx != -1:
                snippet = content[max(0, idx-20):idx+200]
                print(f"         Partial match found — context:\n{snippet}\n")
        return content
    result = content.replace(old, new, 1)
    print(f"  APPLY {description}")
    return result


def main():
    check_xcode_not_running()

    with open(PBXPROJ, "r", encoding="utf-8") as f:
        content = f.read()

    original = content

    # -------------------------------------------------------------------------
    # Fix 1: Replace old ZavalaTests XCBuildConfiguration entries (inline
    # build settings) with xcconfig-backed ones.
    # -------------------------------------------------------------------------
    content = apply_fix(
        content,
        "Replace ZavalaTests Debug build configuration with xcconfig-backed version",
        old=(
            "\t\t0899399E306F6D3E00E4EF4E /* Debug */ = {\n"
            "\t\t\tisa = XCBuildConfiguration;\n"
            "\t\t\tbuildSettings = {\n"
            "\t\t\t\tCODE_SIGN_IDENTITY = \"Apple Development\";\n"
            "\t\t\t\tCOPY_PHASE_STRIP = NO;\n"
            "\t\t\t\tGCC_DYNAMIC_NO_PIC = NO;\n"
            "\t\t\t\tGCC_OPTIMIZATION_LEVEL = 0;\n"
            "\t\t\t\tPRODUCT_NAME = ZavalaTests;\n"
            "\t\t\t};\n"
            "\t\t\tname = Debug;\n"
            "\t\t};"
        ),
        new=(
            "\t\t0899399E306F6D3E00E4EF4E /* Debug */ = {\n"
            "\t\t\tisa = XCBuildConfiguration;\n"
            "\t\t\tbaseConfigurationReferenceAnchor = 5158D24730626C1500141153 /* xcconfig */;\n"
            "\t\t\tbaseConfigurationReferenceRelativePath = ZavalaTests.xcconfig;\n"
            "\t\t\tbuildSettings = {\n"
            "\t\t\t};\n"
            "\t\t\tname = Debug;\n"
            "\t\t};"
        ),
    )

    content = apply_fix(
        content,
        "Replace ZavalaTests Release build configuration with xcconfig-backed version",
        old=(
            "\t\t0899399F306F6D3E00E4EF4E /* Release */ = {\n"
            "\t\t\tisa = XCBuildConfiguration;\n"
            "\t\t\tbuildSettings = {\n"
            "\t\t\t\tCODE_SIGN_IDENTITY = \"Apple Development\";\n"
            "\t\t\t\tCOPY_PHASE_STRIP = YES;\n"
            "\t\t\t\tDEBUG_INFORMATION_FORMAT = \"dwarf-with-dsym\";\n"
            "\t\t\t\tPRODUCT_NAME = ZavalaTests;\n"
            "\t\t\t};\n"
            "\t\t\tname = Release;\n"
            "\t\t};"
        ),
        new=(
            "\t\t0899399F306F6D3E00E4EF4E /* Release */ = {\n"
            "\t\t\tisa = XCBuildConfiguration;\n"
            "\t\t\tbaseConfigurationReferenceAnchor = 5158D24730626C1500141153 /* xcconfig */;\n"
            "\t\t\tbaseConfigurationReferenceRelativePath = ZavalaTests.xcconfig;\n"
            "\t\t\tbuildSettings = {\n"
            "\t\t\t};\n"
            "\t\t\tname = Release;\n"
            "\t\t};"
        ),
    )

    # -------------------------------------------------------------------------
    # Fix 2a: Add XCLocalSwiftPackageReference section for VinOutlineKit
    # -------------------------------------------------------------------------
    local_pkg_section = (
        "/* Begin XCLocalSwiftPackageReference section */\n"
        f"\t\t{LOCAL_PKG_ID} /* VinOutlineKit */ = {{\n"
        "\t\t\tisa = XCLocalSwiftPackageReference;\n"
        "\t\t\trelativePath = VinOutlineKit;\n"
        "\t\t};\n"
        "/* End XCLocalSwiftPackageReference section */\n"
    )

    content = apply_fix(
        content,
        "Add XCLocalSwiftPackageReference section for VinOutlineKit",
        old="/* End XCSwiftPackageProductDependency section */\n\t};\n\trootObject",
        new=(
            "/* End XCSwiftPackageProductDependency section */\n"
            + local_pkg_section
            + "\t};\n\trootObject"
        ),
    )

    # -------------------------------------------------------------------------
    # Fix 2b: Add VinOutlineKit to packageReferences in PBXProject
    # -------------------------------------------------------------------------
    content = apply_fix(
        content,
        "Add VinOutlineKit to packageReferences",
        old="\t\t\tpackageReferences = (\n\t\t\t);",
        new=(
            "\t\t\tpackageReferences = (\n"
            f"\t\t\t\t{LOCAL_PKG_ID} /* VinOutlineKit */,\n"
            "\t\t\t);"
        ),
    )

    # -------------------------------------------------------------------------
    # Fix 2c: Wire package pointer into XCSwiftPackageProductDependency entries
    # -------------------------------------------------------------------------
    for obj_id in ("5126E7562AEF484000015491", "51408FFB2AEF44DC006AEE75"):
        content = apply_fix(
            content,
            f"Add package pointer to XCSwiftPackageProductDependency {obj_id}",
            old=(
                f"\t\t{obj_id} /* VinOutlineKit */ = {{\n"
                "\t\t\tisa = XCSwiftPackageProductDependency;\n"
                "\t\t\tproductName = VinOutlineKit;\n"
                "\t\t};"
            ),
            new=(
                f"\t\t{obj_id} /* VinOutlineKit */ = {{\n"
                "\t\t\tisa = XCSwiftPackageProductDependency;\n"
                f"\t\t\tpackage = {LOCAL_PKG_ID} /* VinOutlineKit */;\n"
                "\t\t\tproductName = VinOutlineKit;\n"
                "\t\t};"
            ),
        )

    # -------------------------------------------------------------------------
    # Write back only if something changed
    # -------------------------------------------------------------------------
    if content == original:
        print("\nNo changes were needed.")
    else:
        with open(PBXPROJ, "w", encoding="utf-8") as f:
            f.write(content)
        print("\nproject.pbxproj updated successfully.")


if __name__ == "__main__":
    main()
