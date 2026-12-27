# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: tkomeno <tkomeno@student.42tokyo.jp>       +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2022/09/18 11:44:09 by tkomeno           #+#    #+#              #
#    Updated: 2022/10/19 16:35:28 by tkomeno          ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

NAME		=	fractol

LIBFT_PATH	=	./libraries/libft
FT_PRINTF_PATH	=	./libraries/ft_printf
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
MLX_PATH = ./libraries/mlx-macos
MLX_LIBS = -framework AppKit -framework CoreGraphics -framework ImageIO
else
MLX_PATH = ./libraries/mlx-linux
MLX_LIBS = -lX11 -lXext -lm
endif

INCLUDES = -I includes -I $(LIBFT_PATH)/includes -I $(FT_PRINTF_PATH)/includes -I $(MLX_PATH)
CFLAGS = -Wall -Werror -Wextra -O2 -MMD -MP $(INCLUDES)
LIBS_PATH = -L$(LIBFT_PATH) -L$(MLX_PATH) -L$(FT_PRINTF_PATH)
LIBS = -lft -lftprintf -lmlx $(MLX_LIBS)

FILES 		=	main.c \
				atof.c \
				calculate_fractal.c \
				camera_movement.c \
				change_color.c \
				check_args.c \
				close_window.c \
				colors.c \
				determine_fractal.c \
				draw_and_put_image.c \
				draw_fractal.c \
				finalized_with_success.c \
				handle_keypress.c \
				init_fractal.c \
				init_mlx.c \
				mouse_hook.c \
				pixel_put.c \
				print_error.c \
				set_color.c \
				set_complex_coord.c \
				utils.c \
				zoom_on_key.c

SRCS		=	$(addprefix sources/,$(FILES))

OBJS		=	$(SRCS:.c=.o)

CC		=	clang

CP		=	@cp -r

all: $(NAME)

$(NAME): $(OBJS) $(LIBFT_PATH)/libft.a $(FT_PRINTF_PATH)/libftprintf.a $(MLX_PATH)/libmlx.a
	$(CC) $(OBJS) -o $(NAME) $(LIBS_PATH) $(LIBS)

$(LIBFT_PATH)/libft.a: $(wildcard $(LIBFT_PATH)/sources/*.c $(LIBFT_PATH)/includes/*.h) $(LIBFT_PATH)/Makefile
	$(MAKE) -C $(LIBFT_PATH) --no-print-directory

$(FT_PRINTF_PATH)/libftprintf.a: $(wildcard $(FT_PRINTF_PATH)/sources/*.c $(FT_PRINTF_PATH)/includes/*.h) $(FT_PRINTF_PATH)/Makefile
	$(MAKE) -C $(FT_PRINTF_PATH) --no-print-directory

$(MLX_PATH)/libmlx.a: $(wildcard $(MLX_PATH)/*.c $(MLX_PATH)/*.m $(MLX_PATH)/*.h) $(MLX_PATH)/Makefile
	$(MAKE) -C $(MLX_PATH) --no-print-directory

clean:
	$(RM) $(OBJS) $(OBJS:.o=.d)
	$(MAKE) clean -C $(LIBFT_PATH) --no-print-directory
	$(MAKE) clean -C $(FT_PRINTF_PATH) --no-print-directory
	$(MAKE) clean -C $(MLX_PATH) --no-print-directory

fclean:
	$(RM) $(OBJS) $(NAME) $(OBJS:.o=.d)
	$(MAKE) fclean -C $(LIBFT_PATH) --no-print-directory
	$(MAKE) fclean -C $(FT_PRINTF_PATH) --no-print-directory
	$(MAKE) fclean -C $(MLX_PATH) --no-print-directory

re: fclean
	$(MAKE) all

-include $(OBJS:.o=.d)

.PHONY: all clean fclean re
