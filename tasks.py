"""
Invoke tasks for building Delphi projects.

Usage:
    inv build              # Build all projects (Win32 Release)
    inv build --config Debug
    inv build --platform Win64
    inv build --project MunicipalLibraryVer1
    inv clean              # Clean all build artifacts
    inv list-projects      # List all available projects
"""

import os
import subprocess
from pathlib import Path
from invoke import task, Context

# Delphi version configuration
# Common versions:
#   - 22.0 = Delphi 11 Alexandria
#   - 37.0 = Delphi 13 Florence
# Can be overridden with DELPHI_VERSION environment variable
DELPHI_VERSION = os.environ.get("DELPHI_VERSION", "37.0")
RSVARS_PATH = os.environ.get(
    "RSVARS_PATH",
    rf"C:\Program Files (x86)\Embarcadero\Studio\{DELPHI_VERSION}\bin\rsvars.bat"
)

# Base directory
BASE_DIR = Path(__file__).parent


def get_all_dproj_files() -> list[Path]:
    """Find all .dproj files in the repository."""
    return sorted(BASE_DIR.rglob("*.dproj"))


def get_delphi_env() -> dict:
    """
    Execute rsvars.bat and capture the environment variables it sets.
    Returns a dict with the updated environment.
    """
    if not os.path.exists(RSVARS_PATH):
        raise FileNotFoundError(
            f"rsvars.bat not found at {RSVARS_PATH}\n"
            f"Please update DELPHI_VERSION in tasks.py to match your Delphi installation."
        )

    # Run rsvars.bat and capture environment
    cmd = f'cmd /c ""{RSVARS_PATH}" && set"'
    result = subprocess.run(cmd, capture_output=True, text=True, shell=True)

    if result.returncode != 0:
        raise RuntimeError(f"Failed to run rsvars.bat: {result.stderr}")

    # Parse environment variables from output
    env = os.environ.copy()
    for line in result.stdout.splitlines():
        if "=" in line:
            key, _, value = line.partition("=")
            env[key] = value

    return env


def find_msbuild(env: dict) -> str:
    """
    Find MSBuild.exe path from the environment set by rsvars.bat.
    rsvars.bat sets FrameworkDir which points to .NET Framework directory.
    """
    # Try FrameworkDir from rsvars.bat
    framework_dir = env.get("FrameworkDir", "")
    if framework_dir:
        msbuild_path = Path(framework_dir) / "MSBuild.exe"
        if msbuild_path.exists():
            return str(msbuild_path)

    # Fallback: try common .NET Framework paths
    common_paths = [
        r"C:\Windows\Microsoft.NET\Framework\v4.0.30319\MSBuild.exe",
        r"C:\Windows\Microsoft.NET\Framework64\v4.0.30319\MSBuild.exe",
    ]
    for path in common_paths:
        if os.path.exists(path):
            return path

    # Last resort: assume it's in PATH
    return "msbuild"


def run_msbuild(
    dproj_path: Path,
    env: dict,
    config: str = "Release",
    platform: str = "Win32",
    msbuild_path: str = "msbuild",
) -> tuple[bool, str]:
    """
    Run MSBuild on a single .dproj file.
    Returns (success, output).
    """
    cmd = [
        msbuild_path,
        str(dproj_path),
        f"/p:Config={config}",
        f"/p:Platform={platform}",
        "/t:Build",
        "/v:minimal",
        "/nologo",
    ]

    result = subprocess.run(
        cmd,
        capture_output=True,
        text=True,
        env=env,
        cwd=dproj_path.parent,
    )

    output = result.stdout + result.stderr
    return result.returncode == 0, output


@task
def list_projects(c: Context):
    """List all Delphi projects in the repository."""
    projects = get_all_dproj_files()
    print(f"Found {len(projects)} Delphi projects:\n")
    for proj in projects:
        rel_path = proj.relative_to(BASE_DIR)
        print(f"  - {rel_path}")


@task
def build(
    c: Context,
    config: str = "Release",
    platform: str = "Win32",
    project: str = "",
    stop_on_error: bool = False,
):
    """
    Build Delphi projects using MSBuild.

    Args:
        config: Build configuration (Release or Debug)
        platform: Target platform (Win32 or Win64)
        project: Optional project name filter (partial match)
        stop_on_error: Stop building if a project fails
    """
    print(f"Initializing Delphi environment from: {RSVARS_PATH}")
    try:
        env = get_delphi_env()
    except FileNotFoundError as e:
        print(f"ERROR: {e}")
        return

    msbuild_path = find_msbuild(env)
    print(f"Using MSBuild: {msbuild_path}")
    print(f"Building with Config={config}, Platform={platform}\n")

    projects = get_all_dproj_files()

    # Filter by project name if specified
    if project:
        projects = [p for p in projects if project.lower() in p.stem.lower()]
        if not projects:
            print(f"No projects found matching '{project}'")
            return

    success_count = 0
    fail_count = 0
    failed_projects = []

    for dproj in projects:
        rel_path = dproj.relative_to(BASE_DIR)
        print(f"Building: {rel_path} ... ", end="", flush=True)

        success, output = run_msbuild(dproj, env, config, platform, msbuild_path)

        if success:
            print("OK")
            success_count += 1
        else:
            print("FAILED")
            fail_count += 1
            failed_projects.append((rel_path, output))

            if stop_on_error:
                print(f"\nBuild output:\n{output}")
                print("\nStopping due to --stop-on-error")
                break

    # Summary
    print(f"\n{'='*60}")
    print(f"Build Summary: {success_count} succeeded, {fail_count} failed")

    if failed_projects:
        print("\nFailed projects:")
        for proj, output in failed_projects:
            print(f"\n  {proj}:")
            # Show last few lines of error output
            error_lines = [l for l in output.splitlines() if l.strip()][-5:]
            for line in error_lines:
                print(f"    {line}")


@task
def clean(c: Context):
    """Clean all build artifacts (runs clean.bat)."""
    clean_bat = BASE_DIR / "clean.bat"
    if clean_bat.exists():
        print("Running clean.bat...")
        subprocess.run(["cmd", "/c", str(clean_bat)], cwd=BASE_DIR)
        print("Clean completed.")
    else:
        print("clean.bat not found")


@task
def build_all_configs(c: Context):
    """Build all projects for both Debug and Release configurations."""
    for config in ["Debug", "Release"]:
        print(f"\n{'='*60}")
        print(f"Building all projects with Config={config}")
        print(f"{'='*60}\n")
        build(c, config=config)
