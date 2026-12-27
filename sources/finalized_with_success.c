/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   finalized_with_success.c                           :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: tkomeno <tkomeno@student.42tokyo.jp>       +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2022/10/18 18:27:20 by tkomeno           #+#    #+#             */
/*   Updated: 2022/10/18 18:36:01 by tkomeno          ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include "../includes/fractol.h"

int	finalized_with_success(t_mlx *m)
{
	if (m->img)
		mlx_destroy_image(m->mlx, m->img);
	if (m->win)
		mlx_destroy_window(m->mlx, m->win);
	if (m->mlx)
	{
		mlx_destroy_display(m->mlx);
#ifndef __APPLE__
		free(m->mlx);
#endif
	}
	return (SUCCESS);
}
