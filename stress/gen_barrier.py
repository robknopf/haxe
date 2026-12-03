# Like stress/gen.py, but the threads meet at a spin barrier before each phase instead of being woken by semaphores.
# Usage: gen_barrier.py out.hx PHASES PER THREADS
import sys
PHASES, PER, THREADS = int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
out = ["import sys.thread.Thread;", "import sys.thread.Semaphore;", "import sys.thread.Lock;", "",
       "class Main {", "\tstatic function use(d:Dynamic):Float return (d : Float);", ""]
n = 0
for p in range(PHASES):
    out.append(f"\tstatic function phase{p}(lock:Lock):Float {{\n\t\tvar s = 0.0;")
    for i in range(PER):
        n += 1
        out.append(f"\t\ts += use({0.5 + n * 1e-7:.7f});")
    n += 1
    out.append(f"\t\tlock.wait({1e-6 + n * 1e-9:.9f});")
    out.append("\t\treturn s;\n\t}\n")
out.append("\tstatic function phase(p:Int, lock:Lock):Float {\n\t\treturn switch (p) {")
for p in range(PHASES):
    out.append(f"\t\t\tcase {p}: phase{p}(lock);")
out.append("\t\t\tdefault: 0.0;\n\t\t}\n\t}\n")
out.append(f"""	static function main() {{
		var threads = {THREADS};
		var go = [0];
		var ready = new Semaphore(0);
		var done = new Semaphore(0);
		var failed = 0;
		for (t in 0...threads)
			Thread.create(() -> {{
				var lock = new Lock();
				for (p in 0...{PHASES}) {{
					ready.release();
					while (go[0] <= p) {{}}
					try {{
						phase(p, lock);
					}} catch (e:Dynamic) {{
						failed++;
					}}
					done.release();
				}}
			}});
		for (p in 0...{PHASES}) {{
			for (t in 0...threads)
				if (!ready.tryAcquire(20)) {{
					Sys.println("a thread didn't arrive in phase " + p);
					Sys.exit(2);
				}}
			go[0] = p + 1;
			for (t in 0...threads)
				if (!done.tryAcquire(20)) {{
					Sys.println("a thread stopped in phase " + p);
					Sys.exit(2);
				}}
		}}
		Sys.println("failed: " + failed);
		Sys.exit(failed == 0 ? 0 : 1);
	}}
}}""")
open(sys.argv[1], "w").write("\n".join(out) + "\n")
