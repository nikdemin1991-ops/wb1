#!/usr/bin/env Rscript
# Лабораторная работа 4: поиск экстремумов и оптимизация в R

cat("Версия R:", R.version.string, "\n")
options(digits = 7, scipen = 6)


f <- function(x) x^3 - 6*x^2 + 4*x + 12

curve(f(x), from = -1, to = 5, n = 500, lwd = 2, col = "steelblue",
      main = "f(x) = x^3 - 6x^2 + 4x + 12 на отрезке [-1; 5]",
      xlab = "x", ylab = "f(x)")
abline(h = 0, v = 0, col = "grey70", lty = 3)
grid()


# optimize(): минимизация по умолчанию, maximum = TRUE для максимума
opt_min <- optimize(f, interval = c(-1, 5))
opt_max <- optimize(f, interval = c(-1, 5), maximum = TRUE)

cat("Глобальный минимум: x =", opt_min$minimum, ", f(x) =", opt_min$objective, "\n")
cat("Глобальный максимум: x =", opt_max$maximum, ", f(x) =", opt_max$objective, "\n")
cat("Значения на концах: f(-1) =", f(-1), ", f(5) =", f(5), "\n")


x_crit <- 2 + c(-1, 1) * (2 * sqrt(6) / 3)   # критические точки
cat("Критические точки f'(x) = 0:", x_crit, "\n")

parts <- list(c(-1, x_crit[1]), c(x_crit[1], x_crit[2]), c(x_crit[2], 5))
for (i in seq_along(parts)) {
  iv <- parts[[i]]
  lo <- optimize(f, interval = iv)
  hi <- optimize(f, interval = iv, maximum = TRUE)
  cat(sprintf("Подынтервал [%7.4f; %7.4f]: min x = %7.4f (f = %8.4f), max x = %7.4f (f = %8.4f)\n",
              iv[1], iv[2], lo$minimum, lo$objective, hi$maximum, hi$objective))
}

# Локальный максимум и локальный минимум «внутри» отрезка:
local_max <- optimize(f, interval = c(-1, x_crit[2]), maximum = TRUE)
local_min <- optimize(f, interval = c(x_crit[1], 5))
cat(sprintf("Локальный максимум: x = %.6f, f(x) = %.6f\n", local_max$maximum, local_max$objective))
cat(sprintf("Локальный минимум:  x = %.6f, f(x) = %.6f\n", local_min$minimum, local_min$objective))


curve(f(x), from = -1, to = 5, n = 500, lwd = 2, col = "steelblue",
      main = "Экстремумы функции f(x) на [-1; 5]", xlab = "x", ylab = "f(x)")
points(opt_max$maximum, opt_max$objective, pch = 19, col = "red", cex = 1.6)
points(opt_min$minimum, opt_min$objective, pch = 19, col = "darkgreen", cex = 1.6)
points(c(-1, 5), f(c(-1, 5)), pch = 17, col = "purple", cex = 1.4)
text(opt_max$maximum, opt_max$objective, "глоб. max", pos = 3, col = "red")
text(opt_min$minimum, opt_min$objective, "глоб. min", pos = 1, col = "darkgreen")
legend("bottomleft", bty = "n",
       legend = c("f(x)", "глобальный max", "глобальный min", "концы отрезка"),
       col = c("steelblue", "red", "darkgreen", "purple"),
       pch = c(NA, 19, 19, 17), lty = c(1, NA, NA, NA))
grid()


g <- function(v) {
  x <- v[1]; y <- v[2]
  (x - 2)^2 + (y + 3)^2 + x * y
}

start <- c(0, 0)
res_nm <- optim(start, g, method = "Nelder-Mead", control = list(maxit = 1000, reltol = 1e-12))
res_bf <- optim(start, g, method = "BFGS",        control = list(maxit = 1000, reltol = 1e-12))

cat("Nelder-Mead: x =", res_nm$par[1], " y =", res_nm$par[2],
    " g =", res_nm$value, " итераций =", res_nm$counts[["function"]],
    " convergence =", res_nm$convergence, "\n")
cat("BFGS:        x =", res_bf$par[1], " y =", res_bf$par[2],
    " g =", res_bf$value, " итераций =", res_bf$counts[["function"]],
    " convergence =", res_bf$convergence, "\n")

# Точное решение из системы 2(x-2)+y = 0, 2(y+3)+x = 0:
x_star <- 14/3; y_star <- -16/3
cat(sprintf("Точное решение: x = 14/3 = %.6f, y = -16/3 = %.6f, g = -111/9 = %.6f\n",
            x_star, y_star, g(c(x_star, y_star))))
cat(sprintf("Ошибка NM: %.3e | ошибка BFGS: %.3e\n",
            sqrt(sum((res_nm$par - c(x_star, y_star))^2)),
            sqrt(sum((res_bf$par - c(x_star, y_star))^2))))


xs <- seq(0, 9, length.out = 80)
ys <- seq(-9, 0, length.out = 80)
z  <- outer(xs, ys, function(x, y) (x - 2)^2 + (y + 3)^2 + x * y)

filled.contour(xs, ys, z, nlevels = 30, color.palette = terrain.colors,
               main = "Контурный график g(x, y) и точка минимума",
               xlab = "x", ylab = "y",
               plot.axes = {
                 contour(xs, ys, z, nlevels = 10, drawlabels = FALSE,
                         col = "white", add = TRUE)
                 points(res_bf$par[1], res_bf$par[2], pch = 19, col = "red", cex = 2)
                 text(res_bf$par[1], res_bf$par[2], "минимум", pos = 4, col = "red")
                 axis(1); axis(2); box()
               })


p <- persp(xs, ys, z, theta = 35, phi = 25, expand = 0.7,
           col = "lightblue", border = NA, shade = 0.35, ticktype = "detailed",
           xlab = "x", ylab = "y", zlab = "g(x, y)",
           main = "Поверхность g(x, y) и точка минимума")

# Проекция найденной точки на поверхность:
pt <- trans3d(res_bf$par[1], res_bf$par[2], res_bf$value, pmat = p)
points(pt, pch = 19, col = "red", cex = 2)


V <- 32
price_bottom <- 200   # руб./м^2
price_wall   <- 100   # руб./м^2

h_of_x <- function(x) V / x^2
C <- function(x) price_bottom * x^2 + 4 * x * h_of_x(x) * price_wall
# то же самое: C(x) = 200*x^2 + 12800/x

res <- optim(par = 3, fn = C, method = "L-BFGS-B",
             lower = 0.5, upper = 10,
             control = list(factr = 1e2))

x_opt <- res$par[1]
h_opt <- h_of_x(x_opt)
cat(sprintf("L-BFGS-B: x = %.6f м, h = %.6f м, C = %.2f руб.\n",
            x_opt, h_opt, res$value))
cat(sprintf("Проверка объёма: x^2 * h = %.6f м^3\n", x_opt^2 * h_opt))
cat(sprintf("convergence = %d, итераций = %d\n", res$convergence, res$counts[["function"]]))

# Аналитическая проверка: C'(x) = 400x - 12800/x^2 = 0  =>  x^3 = 32
x_an <- V^(1/3)
cat(sprintf("Аналитически: x = h = 32^(1/3) = %.6f м, C = %.2f руб.\n",
            x_an, C(x_an)))


curve(C(x), from = 0.5, to = 10, n = 400, lwd = 2, col = "steelblue",
      main = "Затраты на материал C(x)", xlab = "x (м)", ylab = "C (руб.)")
points(x_opt, res$value, pch = 19, col = "red", cex = 1.6)
text(x_opt, res$value, sprintf(" x=%.3f\n C=%.0f", x_opt, res$value), pos = 4, col = "red")
grid()


C2 <- function(v) {
  x <- v[1]; h <- v[2]
  price_bottom * x^2 + 4 * x * h * price_wall + 1e4 * (x^2 * h - V)^2
}

res2 <- optim(c(3, 3), C2, method = "L-BFGS-B",
              lower = c(0.5, 0.1), upper = c(10, 100),
              control = list(maxit = 5000, factr = 1e1))

cat(sprintf("Двумерная задача: x = %.6f, h = %.6f, штраф+затраты = %.2f, x^2*h = %.6f\n",
            res2$par[1], res2$par[2], res2$value, res2$par[1]^2 * res2$par[2]))
