#include <stdio.h>
#include <string.h>
#include <gpg-error.h>

int main(void)
{
    const char *version = gpg_error_check_version(NULL);
    gpg_error_t err = gpg_error(GPG_ERR_ENOMEM);

    if (!version)
        return 1;
    printf("libgpg-error %s\n", version);
    printf("%s: %s\n", gpg_strsource(err), gpg_strerror(err));
    if (gpg_err_code(err) != GPG_ERR_ENOMEM)
        return 1;
    return 0;
}
