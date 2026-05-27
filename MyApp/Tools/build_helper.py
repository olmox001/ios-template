#!/usr/bin/env python3
"""
Build & Deploy Helper Script
Provides utilities for managing builds, deployments, and CI/CD
"""

import subprocess
import os
import sys
import json
from datetime import datetime

def run_command(cmd, verbose=False):
    """Run a shell command"""
    if verbose:
        print(f"Running: {' '.join(cmd)}")
    result = subprocess.run(cmd, capture_output=True, text=True)
    return result.returncode, result.stdout, result.stderr

def build_for_simulator(app_name="MyApp"):
    """Build app for iOS Simulator"""
    print(f"Building {app_name} for Simulator...")
    cmd = [
        "xcodebuild", "build",
        "-project", f"{app_name}.xcodeproj",
        "-scheme", app_name,
        "-configuration", "Debug",
        "-sdk", "iphonesimulator",
        "BUILD_DIR=build/simulator"
    ]
    code, stdout, stderr = run_command(cmd)
    if code == 0:
        print("✓ Simulator build successful")
    else:
        print(f"✗ Simulator build failed:\n{stderr}")
    return code == 0

def build_for_device(app_name="MyApp"):
    """Build app for physical device"""
    print(f"Building {app_name} for Device...")
    cmd = [
        "xcodebuild", "build",
        "-project", f"{app_name}.xcodeproj",
        "-scheme", app_name,
        "-configuration", "Release",
        "-sdk", "iphoneos",
        "BUILD_DIR=build/device"
    ]
    code, stdout, stderr = run_command(cmd)
    if code == 0:
        print("✓ Device build successful")
    else:
        print(f"✗ Device build failed:\n{stderr}")
    return code == 0

def test_app(app_name="MyApp"):
    """Run unit tests"""
    print(f"Running tests for {app_name}...")
    cmd = [
        "xcodebuild", "test",
        "-project", f"{app_name}.xcodeproj",
        "-scheme", app_name,
        "-configuration", "Debug"
    ]
    code, stdout, stderr = run_command(cmd)
    if code == 0:
        print("✓ All tests passed")
    else:
        print(f"✗ Tests failed:\n{stderr}")
    return code == 0

def generate_build_report(app_name="MyApp"):
    """Generate build report"""
    timestamp = datetime.now().isoformat()
    report = {
        "app": app_name,
        "timestamp": timestamp,
        "builds": {
            "simulator": os.path.exists(f"build/simulator/{app_name}.app"),
            "device": os.path.exists(f"build/device/{app_name}.app"),
            "ipa": os.path.exists(f"build/{app_name}.ipa")
        }
    }
    
    report_file = f"build/report_{timestamp.replace(':', '-')}.json"
    os.makedirs("build", exist_ok=True)
    with open(report_file, 'w') as f:
        json.dump(report, f, indent=2)
    
    print(f"✓ Report generated: {report_file}")
    return report

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python build_helper.py [simulator|device|test|report|all]")
        sys.exit(1)
    
    action = sys.argv[1]
    app_name = sys.argv[2] if len(sys.argv) > 2 else "MyApp"
    
    if action == "simulator":
        build_for_simulator(app_name)
    elif action == "device":
        build_for_device(app_name)
    elif action == "test":
        test_app(app_name)
    elif action == "report":
        generate_build_report(app_name)
    elif action == "all":
        test_app(app_name)
        build_for_simulator(app_name)
        build_for_device(app_name)
        generate_build_report(app_name)
    else:
        print(f"Unknown action: {action}")
        sys.exit(1)
