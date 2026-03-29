import packages
from options import Cols


import subprocess
import sys


class Software:
    @staticmethod
    def install_packages(command: list[str], packages: list[str]):
        try:
            subprocess.run(command + packages, check=True)
            print(
                f"{Cols.INFO}[+] Packages have been successfully installed.{Cols.END}"
            )

        except subprocess.CalledProcessError as e:
            print(f"{Cols.ERROR}[-] Error when installing packages: {e}{Cols.END}")
            sys.exit(1)

        except Exception as e:
            print(f"{Cols.ERROR}[-] Unexpected error: {e}{Cols.END}")
            sys.exit(1)

    @staticmethod
    def install_all_packages():
        print(":: Installing drivers...")
        Software.install_packages(packages.DEFAULT_CMD, packages.INTEL_PACKAGES)

        print(":: Installing base packages...")
        Software.install_packages(packages.DEFAULT_CMD, packages.BASE_PACKAGES)

        print(":: Installing packages from AUR...")
        Software.install_packages(packages.AUR_CMD, packages.AUR_PACKAGES)
