/* Petit superviseur : lance une commande, laisse passer stdout/stderr,
   et écrit une ligne « elapsed_ns cpu_ns maxrss_kib exit » dans le fichier
   donné. On s'en sert parce qu'un wait4 depuis le processus Python gonfle
   ru_maxrss : le maximum compte le clone de l'interpréteur avant exec. */
#define _GNU_SOURCE
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

int main(int argc, char **argv) {
    if (argc < 3) {
        fprintf(stderr, "usage: %s METAFILE CMD [ARG...]\n", argv[0]);
        return 2;
    }
    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    pid_t pid = fork();
    if (pid < 0) { perror("fork"); return 127; }
    if (pid == 0) {
        execvp(argv[2], argv + 2);
        perror("execvp");
        _exit(127);
    }
    int status = 0;
    struct rusage ru;
    if (wait4(pid, &status, 0, &ru) < 0) { perror("wait4"); return 127; }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    long long elapsed_ns = (long long)(t1.tv_sec - t0.tv_sec) * 1000000000LL
                         + (t1.tv_nsec - t0.tv_nsec);
    long long cpu_ns = (long long)ru.ru_utime.tv_sec * 1000000000LL
                     + (long long)ru.ru_utime.tv_usec * 1000LL
                     + (long long)ru.ru_stime.tv_sec * 1000000000LL
                     + (long long)ru.ru_stime.tv_usec * 1000LL;
    int exitcode = WIFEXITED(status) ? WEXITSTATUS(status)
                 : WIFSIGNALED(status) ? 128 + WTERMSIG(status) : 127;
    FILE *f = fopen(argv[1], "w");
    if (!f) { perror("fopen"); return 127; }
    fprintf(f, "%lld %lld %ld %d\n", elapsed_ns, cpu_ns, ru.ru_maxrss, exitcode);
    fclose(f);
    return exitcode;
}
