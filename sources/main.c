/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   main.c                                             :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: tkomeno <tkomeno@student.42tokyo.jp>       +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2022/09/28 00:20:01 by tkomeno           #+#    #+#             */
/*   Updated: 2022/10/19 16:23:08 by tkomeno          ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include "../includes/fractol.h"

static int	on_key(int keycode, void *param)
{
	t_mlx	*m;

	m = param;
	handle_keypress(keycode, m);
	if (keycode != XK_Escape)
		draw_and_put_image(m);
	return (0);
}

static int	on_mouse(int button, int x, int y, void *param)
{
	(void)x;
	(void)y;
	mouse_hook(button, param);
	if (button == SCROLL_ZOOM_IN || button == SCROLL_ZOOM_OUT)
		draw_and_put_image(param);
	return (0);
}

static int	on_close(void *param)
{
	return (close_window_x(param));
}

#ifndef __APPLE__
static int	on_expose(void *param)
{
	return (draw_and_put_image(param));
}
#endif

int	main(int argc, char **argv)
{
	t_mlx	m = {0};
	int		status;

	if (!check_args(argc, argv) || !init_fractal(argv, &m.f) || !init_mlx(&m))
		return (ERROR);
#ifdef __APPLE__
	mlx_key_hook(m.win, on_key, &m);
	mlx_close_hook(m.win, on_close, &m);
#else
	mlx_hook(m.win, KeyPress, KeyPressMask, on_key, &m);
	mlx_hook(m.win, DestroyNotify, NoEventMask, on_close, &m);
	mlx_expose_hook(m.win, on_expose, &m);
#endif
	mlx_mouse_hook(m.win, on_mouse, &m);
	status = draw_and_put_image(&m);
	if (status == SUCCESS)
		status = mlx_loop(m.mlx);
	finalized_with_success(&m);
	if (status != SUCCESS)
		return (print_error("Unable to display frame."), ERROR);
	return (SUCCESS);
}
