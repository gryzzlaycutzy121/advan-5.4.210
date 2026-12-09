/* SPDX-License-Identifier: GPL-2.0-only */
/*
 * Copyright (C) 2012 ARM Limited
 */
#ifndef __ASM_VDSO_H
#define __ASM_VDSO_H

/*
 * Default link address for the vDSO.
 * Since we randomise the VDSO mapping, there's little point in trying
 * to prelink this.
 */
#define VDSO_LBASE	0x0

#ifndef __ASSEMBLY__

#include <generated/vdso-offsets.h>
/*
 * vdso_offset_sigtramp WAJIB berasal dari vDSO yang dibangun bersama Image ini
 * (include/generated/vdso-offsets.h, hasil nm vdso.so.dbg). Jangan hardcode:
 * offset 0x5ec dari layout vDSO stok mendarat di tengah __kernel_gettimeofday
 * pada vDSO clang-12 kita (sigreturn asli = 0x694) -> setiap proses yang
 * kembali dari signal handler kena SIGSEGV (terbukti di lkvm: init exit 0xb).
 */
#ifndef vdso_offset_sigtramp
#error "vdso_offset_sigtramp tidak ter-generate: periksa include/generated/vdso-offsets.h"
#endif
#ifdef CONFIG_COMPAT_VDSO
#include <generated/vdso32-offsets.h>
#endif

#define VDSO_SYMBOL(base, name)						   \
({									   \
	(void *)(vdso_offset_##name - VDSO_LBASE + (unsigned long)(base)); \
})

#endif /* !__ASSEMBLY__ */

#endif /* __ASM_VDSO_H */
