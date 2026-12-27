#ifndef MLX_MACOS_H
#define MLX_MACOS_H

/*
 * Small, single-window MiniLibX-compatible subset for these projects.
 * Pixels are 32-bit little-endian 0x00RRGGBB. Call on the main thread.
 * This is not a full replacement for upstream MiniLibX.
 */
void *mlx_init(void);
void *mlx_new_window(void *mlx, int width, int height, const char *title);
void *mlx_new_image(void *mlx, int width, int height);
char *mlx_get_data_addr(void *image, int *bpp, int *stride, int *endian);
int mlx_put_image_to_window(void *mlx, void *window, void *image, int x, int y);
int mlx_key_hook(void *window, int (*callback)(int, void *), void *param);
int mlx_close_hook(void *window, int (*callback)(void *), void *param);
int mlx_mouse_hook(void *window, int (*callback)(int, int, int, void *),
    void *param);
int mlx_loop(void *mlx);
int mlx_loop_end(void *mlx);
int mlx_destroy_image(void *mlx, void *image);
int mlx_destroy_window(void *mlx, void *window);
int mlx_destroy_display(void *mlx);

#endif
