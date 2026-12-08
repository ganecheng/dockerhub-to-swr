# Blender(PE) 加载期依赖闭包检查：找出当前机器上缺失的 DLL。
# 用法: python blender_import_check.py <blender.exe 路径>
#
# blender.exe 的部分依赖（opengl32/avicap32 等系统 DLL）在 Server Core 容器里可能缺失，
# 而加载期缺失时 Git Bash 只会静默报退出码 127，不指明是哪个 DLL；本脚本递归解析
# 静态导入（IMAGE_IMPORT_DESCRIPTOR 闭包）并按 Windows 加载器的搜索路径逐一核对：
#   exe 同目录 → blender.shared（SxS 私有程序集）→ blender.crt → System32
# api-ms-* apiset 由系统 schema 虚拟解析，磁盘上无文件，不做检查；
# 延迟导入只在运行期按需触发，blender --version 不会用到，同样不检查。
import os
import struct
import sys


def parse_imports(path):
    with open(path, 'rb') as f:
        data = f.read()
    if data[:2] != b'MZ':
        return []
    e_lfanew = struct.unpack_from('<I', data, 0x3C)[0]
    if data[e_lfanew:e_lfanew + 4] != b'PE\0\0':
        return []
    num_sections = struct.unpack_from('<H', data, e_lfanew + 6)[0]
    opt_size = struct.unpack_from('<H', data, e_lfanew + 20)[0]
    opt_off = e_lfanew + 24
    magic = struct.unpack_from('<H', data, opt_off)[0]
    dd_off = opt_off + (112 if magic == 0x20B else 96)
    imp_rva = struct.unpack_from('<I', data, dd_off + 8)[0]
    if imp_rva == 0:
        return []
    sections = []
    sect_off = opt_off + opt_size
    for i in range(num_sections):
        s = sect_off + i * 40
        vsize, va, rsize, rptr = struct.unpack_from('<IIII', data, s + 8)
        sections.append((va, max(vsize, rsize), rsize, rptr))

    def rva2off(rva):
        for va, span, rsize, rptr in sections:
            if va <= rva < va + span and rva - va < rsize:
                return rptr + (rva - va)
        return None

    names = []
    off = rva2off(imp_rva)
    if off is None:
        return []
    while off + 20 <= len(data):
        ilt, ts, fch, name_rva, iat = struct.unpack_from('<IIIII', data, off)
        if ilt == 0 and ts == 0 and fch == 0 and name_rva == 0 and iat == 0:
            break
        noff = rva2off(name_rva)
        if noff is not None:
            end = data.find(b'\0', noff)
            if end > noff:
                names.append(data[noff:end].decode('utf-8', 'replace').lower())
        off += 20
    return names


def main():
    exe = os.path.abspath(sys.argv[1])
    root = os.path.dirname(exe)
    shared = os.path.join(root, 'blender.shared')
    crt = os.path.join(root, 'blender.crt')
    sys32 = os.path.join(os.environ.get('WINDIR', r'C:\Windows'), 'System32')
    bundled_dirs = (root, shared, crt)

    def resolve(name):
        for d in bundled_dirs + (sys32,):
            p = os.path.join(d, name)
            if os.path.exists(p):
                return p
        return None

    seen = set()
    missing = {}
    queue = [(exe, 'blender.exe')]
    while queue:
        path, importer = queue.pop()
        if path in seen:
            continue
        seen.add(path)
        for name in parse_imports(path):
            if name.startswith('api-ms-'):
                continue
            target = resolve(name)
            if target is None:
                missing.setdefault(name, set()).add(importer)
            elif target != path and os.path.dirname(target) != sys32:
                # 自带库继续递归；System32 系统库的自身依赖由系统保证，不展开
                queue.append((target, name))

    if missing:
        print('>>> 加载期缺失的 DLL（api-ms-* apiset 未检查）:')
        for name in sorted(missing):
            print('    {}  <- 被引用于 {}'.format(name, ', '.join(sorted(missing[name]))))
        print('>>> 可从同版本 Windows 宿主机 System32 拷贝补齐后重试')
    else:
        print('>>> 静态导入闭包在当前机器上全部可解析（共检查 {} 个模块）'.format(len(seen)))


if __name__ == '__main__':
    main()
