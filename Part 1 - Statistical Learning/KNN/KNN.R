# K-NEAREST NEIGHBORS REGRESSION

# The function takes input matrix x and vector of responses y, 
# t can be a new matrix to make predictions. If t is not specified, x is taken
# The chosen distance is the Euclidean. The output is a vector of predicted responses (as the mean of the k neighbors)

knn_regr <- function (x, y, t=NULL , k=3, dist.method ="euclidean"){
  nx <- length (y) # number of observations in the training set
  if (is.null (t)){
    t <- as.matrix(x)
  } else {
    t <-as.matrix(t)
  }
  nt <- dim(t)[1] # number of observations in the test set
  Dtx <- as.matrix (dist(rbind(t, as.matrix(x)), method = dist.method)) # compute the distance matrix between all points of dimension (nt + nx) x (nt+nx)
  Dtx <- Dtx [1:nt, nt+(1:nx)] # takes the relevant distances (between ts and xs)
  mt <- numeric(nt) # generates a vector of dimension nt
  for (j in 1: nt){ # iterates on each test observation
    d_t_x <- Dtx[j,] # takes the j-th row of the distance matrix
    d_t_x_k <- sort(d_t_x, partial=k)[k] # sorts the first k values and takes the k-th
    N_t_k <- unname(which(d_t_x <= d_t_x_k)) # takes the indexes of the points with distance less than the k-th
    mt[j]= mean(y[N_t_k]) # mean of the responses of the neighbors observations
  }
  return (mt)
}


n <- 200; sde <- .05
x <- sort(2*runif(n)-1)
mx <- 1-x^2; e<-rnorm(n,0,sde)
y <- mx + e
# k <- n/20    # we search the 10 nearest neighbors

colors <- c("red", "blue", "green", "purple")
par(mfrow=c(2,2))
for (i in 1:4) {
  k <- c(1, 10, 50, 100)[i]
  plot(x, y, xlim =c(-1 ,1), ylim =c(-3*sde ,1+3*sde),col=8)
  lines(x, mx, col=4)
  t <- seq (-1,1, by =.025)
  hat_mt <- knn_regr(x, y, t=t, k)
  mse <- mean((y-hat_mt)^2)
  lines(t, hat_mt, col=colors[i], lwd=2)
  points(t, hat_mt ,col=1, pch=19, cex=.5)
  title( main = paste0 ("k-nn regression k=",k,
                        "\n MSE:", round(mse,2)))
}


# K-NEAREST NEIGHBORS CLASSIFICATION

# The function takes input matrix x and vector of categorical responses y = {1,..,K} 
# t can be a new matrix to make predictions. If t is not specified, x is taken
# The chosen distance is the Euclidean. The function returns a list of predicted classes


knn_class <- function(x,y,t=NULL ,k=3, dist.method ="euclidean"){
  nx <- length (y) # number of observations in the training set
  classes <- sort(unique(y)) # takes the classes of y
  nclasses <- length (classes) # number of classes
  if (is.null(t)){t <-as.matrix (x)} else {t <-as.matrix(t)}
  nt <- dim(t)[1] # number of observations in the test set
  Dtx <- as.matrix(dist(rbind(t,as.matrix(x)), method = dist.method)) # computes the distance matrix
  Dtx <- Dtx [1:nt, nt +(1:nx)] # takes the relevant distances (between ts and xs)
  hat_probs_t <- matrix(0, nrow = nt , ncol = nclasses) # generates the matrix that will store the probabilities
  hat_y_t <- numeric(nt) # generates a vector of dimension nt
  for (i in 1:nt){ # iterates on each test observation
    d_t_x <- Dtx[i,] # takes the i-th row of the distance matrix
    d_t_x_k <- sort(d_t_x, partial=k)[k] # sorts the first k values and takes the k-th
    Ntk <- unname(which(d_t_x <= d_t_x_k)) # takes the indexes of the points with distance less than the k-th
    for (j in 1: nclasses){ # iterates on each class
      hat_probs_t[i,j] <- sum(y[Ntk] == classes[j])/length(Ntk) # estimated a posteriori probabilities of each class
    }
    hat_y_t[i] <- classes[which.max(hat_probs_t[i,])] # predicted probability as the max estimated probability (Bayes rule with 0-1 Loss matrix)
  }
  return (list(hat_y_t = hat_y_t, hat_probs_t = hat_probs_t)) # returns a named list of predicted classes
}


n <- 200; sd_eps <-.05
x <- matrix(2*runif(2*n)-1, ncol=2)
px <- exp(-x[ ,1]^2-x[ ,2]^2)
y <- rbinom(n, size=1, prob = px)
# k <- n/20



par(mfrow=c(2,2))
for (k in c(1, 10, 50, 100)) {
  plot(x[ ,1], x[ ,2], xlim =c(-1,1), ylim=c(-1,1), col=y+1, asp=1)
  abline (h=0,v=0, col=8, lty =3)
  lines(sqrt(log(2))* cos(seq(0 ,2*pi, length=201)),
        sqrt(log(2))* sin(seq (0 ,2*pi, length=201)), col=8, lty =2)
  hat_y <- knn_class(x, y, k=k)
  points(x[ ,1],x[ ,2], pch =19, cex =.5, col = hat_y$hat_y_t+1)
  title ( main = paste0("k-nn classification, k=",k,
                         "\n Misclassification rate : ", mean(y!= hat_y$hat_y_t)))
}


# circle color is the actual class, inner color is the predicted class







