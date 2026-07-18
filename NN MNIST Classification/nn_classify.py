#All imports
import numpy as np
import torchvision.datasets as datasets

##################################################
#Load MNIST data.
##################################################
mnist_trainset = datasets.MNIST(root='./data', train=True, download=True, transform=None)
mnist_testset = datasets.MNIST(root='./data', train=False, download=True, transform=None)

#Training data
mnist_traindata = mnist_trainset.data.numpy()
mnist_trainlabel = mnist_trainset.targets.numpy()
print("Training data",mnist_traindata.shape)
print("Training labels",mnist_trainlabel.shape)

#Testing data
mnist_testdata = mnist_testset.data.numpy()
mnist_testlabel = mnist_testset.targets.numpy()
print("Testing data",mnist_testdata.shape)
print("Testing labels",mnist_testlabel.shape)

##################################################
#Prepare MNIST data.
##################################################
train_data  = mnist_traindata.reshape(mnist_traindata.shape[0], -1) / 255.0
train_label = np.eye(10)[mnist_trainlabel.reshape(-1)]

test_data  = mnist_testdata[:1000].reshape(1000, -1) / 255.0
test_label = np.eye(10)[mnist_testlabel[:1000].reshape(-1)]

##################################################
#Define the architecture
##################################################

#Complete the below function to impliment ReLU activation function
def ReLu(inp):
  outp = np.where(inp >= 0.0, inp, 0.0)
  return outp

#Complete the below function to impliment gradient of ReLU activation function
def gradReLu(inp):
  outp = np.where(inp >= 0, 1.0, 0.0)
  return outp

#Complete the below function to impliment softmax activation function
def softmax(inp):
  inp_max = np.max(inp, axis=1, keepdims=True)
  exp = np.exp(inp - inp_max)
  sum_exp = np.sum(exp, axis=1, keepdims=True)
  outp = exp / sum_exp
  return outp


#Complete the below function to impliment forward propagation of data
def fwdPropagate(inputs, weights):
  #Inputs: input data, paramters of network
  W1, W2, W3 = weights
  A0 = inputs

  Z1 = A0 @ W1
  A1 = ReLu(Z1)

  Z2 = A1 @ W2
  A2 = ReLu(Z2)

  Z3 = A2 @ W3
  outps = softmax(Z3)

  #Return the requires outputs, i.e., final output and intermediate activations
  return outps

#Complete the below function to compute the gradients
def computeGradients(inputs, targets, weights):
  #Inputs: input data, targets, parameters of network
  W1, W2, W3 = weights
  A0 = inputs
  epsilon = 1e-6

  #Compute the loss
  Z1 = A0 @ W1
  A1 = ReLu(Z1)

  Z2 = A1 @ W2
  A2 = ReLu(Z2)

  Z3 = A2 @ W3
  predictions = softmax(Z3)

  loss_matrix = targets * np.log(predictions+epsilon)
  loss = np.sum(loss_matrix)

  #Compute the derivative of loss at parameters
  delta_3 = (predictions - targets)
  delta_2 = gradReLu(Z2) * (delta_3 @ W3.T)
  delta_1 = gradReLu(Z1) * (delta_2 @ W2.T)

  dj_dw1 = A0.T @ delta_1
  dj_dw2 = A1.T @ delta_2
  dj_dw3 = A2.T @ delta_3

  #Return the gradients
  return [dj_dw1, dj_dw2, dj_dw3]

#Complete the below function to update the parameters using the above computed gradients
def applyGradients(weights, gradients, learning_rate):
  #Inputs: weights, gradients, and learning rate
  W1, W2, W3 = weights
  dj_dw1, dj_dw2, dj_dw3 = gradients

  W1 = W1 - learning_rate * dj_dw1
  W2 = W2 - learning_rate * dj_dw2
  W3 = W3 - learning_rate * dj_dw3

  weights = [W1, W2, W3]

  #Return the updated parameters
  return weights

#Complete the below function to complete the backpropagation ste
def backPropagate(inputs, targets, weights, learning_rate):
  #Inputs: input data, targets, parameters of network, learning rate of optimization algorithm

  #Compute the gradients
  gradients = computeGradients(inputs, targets, weights)

  #Update the paramters using gradients
  weights = applyGradients(weights, gradients, learning_rate)

  #Return the updated parameters
  return weights


##################################################
#Train the network
##################################################

#Complete the below function to complete the training of network
def training(inputs, targets, batch_size = 200, epochs=30, train_val_split=0.9, learning_rate=0.005):

  #Set the hyperparameters
  hidden_units = 512
  n_classes = 10

  #Split the training data into two parts.
  #Use 90 percent of training data for training the network.
  #Remaining 10 percent as validation data
  train_inputs = inputs[:10000]
  train_targets = targets[:10000]
  val_inputs = inputs[10000:11000]
  val_targets = targets[10000:11000]

  n_batches = int(np.ceil(train_targets.shape[0] / batch_size))

  #Randomly initialize the weights
  input_dim = train_inputs.shape[1]
  W1 = np.random.randn(input_dim, hidden_units) * 0.01
  W2 = np.random.randn(hidden_units, hidden_units) * 0.01
  W3 = np.random.randn(hidden_units, n_classes) * 0.01
  weights = [W1, W2, W3]

  #Interate for epochs times
  for epoch in range(epochs):
    #Shuffle the training data
    indices = np.arange(train_inputs.shape[0])
    np.random.shuffle(indices)
    train_inputs = train_inputs[indices]
    train_targets = train_targets[indices]

    #Interate through the batches of data
    for batch in range(n_batches):
      #Get the batch of data
      start_idx = int(batch * batch_size)
      end_idx = int(start_idx + batch_size)
      batch_inputs = train_inputs[start_idx:end_idx]
      batch_targets = train_targets[start_idx:end_idx]

      #Forward propagation
      activations = fwdPropagate(batch_inputs, weights)

      #Backward propagation
      weights = backPropagate(batch_inputs, batch_targets, weights, learning_rate)

    #Compute outpus on trianing data
    train_preds = fwdPropagate(train_inputs, weights)

    #Compute training accuracy, and training error
    train_loss_matrix = train_targets * np.log(train_preds + 1e-9)
    train_error = -np.sum(train_loss_matrix) / train_inputs.shape[0]
    train_accuracy = np.mean(np.argmax(train_preds, axis=1) == np.argmax(train_targets, axis=1))

    #Compute outputs on validation data
    val_preds = fwdPropagate(val_inputs, weights)

    #Compute validation accuracy, and validation error
    val_loss_matrix = val_targets * np.log(val_preds + 1e-9)
    val_error = -np.sum(val_loss_matrix) / val_inputs.shape[0]
    val_accuracy = np.mean(np.argmax(val_preds, axis=1) == np.argmax(val_targets, axis=1))

    #Print the statistics of training, i.e., training error, training accuracy, validation error, and validation accuracy
    print(f"Epoch {epoch+1}/{epochs} | Train Err: {train_error:.4f} | Train Acc: {train_accuracy:.4f} | Val Err: {val_error:.4f} | Val Acc: {val_accuracy:.4f}")

  #Save the parameters of network
  #np.save('network_weights.npy', np.array(weights, dtype=object))
  return weights

#Call the training function to train the network
weights = training(train_data, train_label)

##################################################
#Evaluate the performance on test data
##################################################
test_preds = fwdPropagate(test_data, weights)

test_loss_matrix = test_label * np.log(test_preds + 1e-9)
test_error = -np.sum(test_loss_matrix) / test_data.shape[0]
test_accuracy = np.mean(np.argmax(test_preds, axis=1) == np.argmax(test_label, axis=1))

print(f"Test Error: {test_error:.4f} | Test Accuracy: {test_accuracy:.4f}")
