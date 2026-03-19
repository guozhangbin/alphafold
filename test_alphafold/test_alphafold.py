#!/usr/bin/env python3

"""
AlphaFold 安装测试脚本
"""

import sys

# 测试 AlphaFold 3 导入
try:
    print("测试 AlphaFold 3 导入...")
    import alphafold3
    print("✓ AlphaFold 3 导入成功")
except ImportError as e:
    print(f"✗ AlphaFold 3 导入失败: {e}")

# 测试 AlphaFold 2 导入
try:
    print("\n测试 AlphaFold 2 导入...")
    import alphafold
    print("✓ AlphaFold 2 导入成功")
except ImportError as e:
    print(f"✗ AlphaFold 2 导入失败: {e}")

# 测试核心依赖
dependencies = [
    "jax",
    "numpy",
    "tensorflow",
    "matplotlib",
    "biopython",
    "dm_haiku",
    "ml_collections",
    "openmm"
]

print("\n测试核心依赖...")
for dep in dependencies:
    try:
        __import__(dep)
        print(f"✓ {dep} 导入成功")
    except ImportError as e:
        print(f"✗ {dep} 导入失败: {e}")

print("\n测试完成！")
