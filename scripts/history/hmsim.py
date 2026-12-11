"""The harness in Apple's simulator, for the history plan's measurements (docs/history.md).

The app (harness/Harness.swift and harness/Phone.swift) is built here with swiftc, signed ad hoc, and installed on a
simulator device made for these measurements, named DEVICE (an iPad with HM_SIM=ipad in the environment):
`python3 -I hmsim.py build` builds it, and `python3 -I hmsim.py delete` removes the device. It never touches the
devices phone/test makes. Its IO folder is Documents/hm in the app's data container, which the driver
reaches as a folder on this Mac.
"""
import json, os, plistlib, shutil, subprocess, sys, time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hmlib

DEVICE = 'Auster HM iPhone'
TYPE = 'com.apple.CoreSimulator.SimDeviceType.iPhone-17'
if os.environ.get('HM_SIM') == 'ipad':  # the page's wide layout, whose menus the drivers know (the iPhone's is narrow)
    DEVICE = 'Auster HM iPad'
    TYPE = 'com.apple.CoreSimulator.SimDeviceType.iPad-Pro-13-inch-M5-12GB'
ID = 'local.auster.hm.phone'
BUILD = os.path.join(hmlib.WS, 'runs', 'hm-build')
APP = os.path.join(BUILD, 'HMPhone.app')


def run(*a, **kw):
    return subprocess.run(a, check=True, capture_output=True, text=True, **kw).stdout.strip()


def udid(make=True):
    devs = json.loads(run('xcrun', 'simctl', 'list', 'devices', '-j'))['devices']
    for l in devs.values():
        for d in l:
            if d['name'] == DEVICE:
                return d['udid']
    if not make:
        return None
    rts = json.loads(run('xcrun', 'simctl', 'list', 'runtimes', '-j'))['runtimes']
    rt = [r['identifier'] for r in rts if r['isAvailable'] and any(t['identifier'] == TYPE for t in r['supportedDeviceTypes'])][-1]
    return run('xcrun', 'simctl', 'create', DEVICE, TYPE, rt)


def boot():
    u = udid()
    subprocess.run(['xcrun', 'simctl', 'bootstatus', u, '-b'], check=True, capture_output=True)
    return u


def build():
    h = os.path.join(hmlib.HERE, 'harness')
    if os.path.exists(APP):
        shutil.rmtree(APP)
    os.makedirs(APP)
    sdk = run('xcrun', '--sdk', 'iphonesimulator', '--show-sdk-path')
    run('xcrun', '-sdk', 'iphonesimulator', 'swiftc', '-parse-as-library', '-O', '-target', 'arm64-apple-ios17.0-simulator',
        '-sdk', sdk, os.path.join(h, 'Harness.swift'), os.path.join(h, 'Phone.swift'), '-o', os.path.join(APP, 'HMPhone'))
    plistlib.dump({'CFBundleIdentifier': ID, 'CFBundleExecutable': 'HMPhone', 'CFBundleName': 'HMPhone',
                   'CFBundlePackageType': 'APPL', 'CFBundleShortVersionString': '1.0', 'CFBundleVersion': '1',
                   'MinimumOSVersion': '17.0', 'UIDeviceFamily': [1, 2], 'UILaunchScreen': {},
                   'CFBundleSupportedPlatforms': ['iPhoneSimulator'], 'LSRequiresIPhoneOS': True,
                   'NSAppTransportSecurity': {'NSAllowsLocalNetworking': True}},
                  open(os.path.join(APP, 'Info.plist'), 'wb'))
    run('codesign', '-s', '-', '--force', APP)


def install(fresh=True):
    u = boot()
    if fresh:
        subprocess.run(['xcrun', 'simctl', 'terminate', u, ID], capture_output=True)
        subprocess.run(['xcrun', 'simctl', 'uninstall', u, ID], capture_output=True)
        run('xcrun', 'simctl', 'install', u, APP)
    return u


def box(u):
    return os.path.join(run('xcrun', 'simctl', 'get_app_container', u, ID, 'data'), 'Documents', 'hm')


class Phone(hmlib.Harness):
    """The app on the device, started with a config (as hmlib.Mac); `io` is a folder on the Mac where its log is copied
    when it ends, since the app's own folder goes with the device."""

    def __init__(self, io, store, url=None, mac=None, fresh=True):
        self.u = install(fresh)
        self.copy_to = io
        d = box(self.u)
        os.makedirs(d, exist_ok=True)
        for f in os.listdir(d):
            os.remove(os.path.join(d, f))
        hmlib.Harness.__init__(self, d)
        self.store = store
        json.dump(hmlib.config(store, url, mac), open(os.path.join(d, 'config'), 'w'))
        self.launch()

    def launch(self):
        run('xcrun', 'simctl', 'launch', self.u, ID)
        end = time.time() + 20
        while time.time() < end and not any('harness up' in l for l in self.log()):
            time.sleep(0.1)

    def kill(self):
        subprocess.run(['xcrun', 'simctl', 'terminate', self.u, ID], capture_output=True)
        os.makedirs(self.copy_to, exist_ok=True)
        if os.path.exists(os.path.join(self.io, 'log')):
            shutil.copy(os.path.join(self.io, 'log'), os.path.join(self.copy_to, 'log'))


def delete():
    u = udid(make=False)
    if u:
        subprocess.run(['xcrun', 'simctl', 'shutdown', u], capture_output=True)
        run('xcrun', 'simctl', 'delete', u)
    print('deleted' if u else 'no device')


if __name__ == '__main__':
    {'build': build, 'delete': delete, 'boot': lambda: print(boot())}[sys.argv[1]]()
