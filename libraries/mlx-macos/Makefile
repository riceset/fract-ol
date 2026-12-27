NAME = libmlx.a
CC = clang
CFLAGS = -Wall -Wextra -Werror -O2

all: $(NAME)

$(NAME): mlx.o
	ar rcs $@ $^

mlx.o: mlx.m mlx.h
	$(CC) $(CFLAGS) -fobjc-arc -c $< -o $@

clean:
	$(RM) mlx.o

fclean: clean
	$(RM) $(NAME)

re: fclean
	$(MAKE) all

.PHONY: all clean fclean re
