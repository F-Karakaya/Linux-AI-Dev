import os
import time
import signal
import sys
import logging
import argparse
import random
import json

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.StreamHandler(sys.stdout),
        logging.FileHandler('training.log')
    ]
)
logger = logging.getLogger(__name__)

# Global flag for graceful shutdown
shutdown_flag = False

def signal_handler(signum, frame):
    global shutdown_flag
    logger.info(f"Received signal {signum}. Initiating graceful shutdown...")
    shutdown_flag = True

def mock_training_loop(epochs, batch_size, output_dir):
    """
    Simulates a training loop with logging, checkpointing, and resource awareness.
    """
    logger.info(f"Starting training for {epochs} epochs with batch size {batch_size}...")
    logger.info(f"Checkpoints will be saved to {output_dir}")

    if not os.path.exists(output_dir):
        os.makedirs(output_dir)

    for epoch in range(1, epochs + 1):
        if shutdown_flag:
            logger.info("Shutdown signal received. Saving state and exiting...")
            save_checkpoint(epoch, output_dir, final=True)
            sys.exit(0)

        logger.info(f"Epoch {epoch}/{epochs} started.")
        
        # Simulate batch processing
        steps = 10
        for step in range(1, steps + 1):
            if shutdown_flag:
                 break
            
            # Simulate computation time
            time.sleep(0.5) 
            
            # Simulate loss calculation
            loss = max(0, 1.0 - (0.01 * epoch) - (0.001 * step) + random.uniform(-0.05, 0.05))
            
            if step % 2 == 0:
                logger.info(f"Epoch {epoch}, Step {step}/{steps} - Loss: {loss:.4f}")

        # Save checkpoint periodically
        if epoch % 2 == 0:
            save_checkpoint(epoch, output_dir)

        # Simulate validation
        val_accuracy = min(0.99, 0.5 + (0.05 * epoch) + random.uniform(-0.01, 0.01))
        logger.info(f"Epoch {epoch} completed. Validation Accuracy: {val_accuracy:.2%}")

    logger.info("Training completed successfully.")
    save_checkpoint(epochs, output_dir, final=True)

def save_checkpoint(epoch, output_dir, final=False):
    filename = "final_model.pth" if final else f"checkpoint_epoch_{epoch}.pth"
    filepath = os.path.join(output_dir, filename)
    logger.info(f"Saving processing state to {filepath}...")
    
    # Simulate saving a model file
    dummy_data = {
        "epoch": epoch,
        "model_state": "mock_weights_bytes",
        "optimizer_state": "mock_optimizer_bytes"
    }
    with open(filepath, 'w') as f:
        json.dump(dummy_data, f)
        
    logger.info("Checkpoint saved.")

def main():
    parser = argparse.ArgumentParser(description="Simulate AI Model Training on Linux")
    parser.add_argument("--epochs", type=int, default=5, help="Number of training epochs")
    parser.add_argument("--batch-size", type=int, default=32, help="Batch size")
    parser.add_argument("--output-dir", type=str, default="checkpoints", help="Directory to save checkpoints")
    
    args = parser.parse_args()

    # Register signal handlers for graceful shutdown (SIGINT, SIGTERM)
    signal.signal(signal.SIGINT, signal_handler)
    signal.signal(signal.SIGTERM, signal_handler)

    logger.info("Environment Setup:")
    logger.info(f"  Python Version: {sys.version.split()[0]}")
    logger.info(f"  PID: {os.getpid()}")
    try:
        import torch
        logger.info(f"  PyTorch Version: {torch.__version__}")
        logger.info(f"  CUDA Available: {torch.cuda.is_available()}")
        if torch.cuda.is_available():
            logger.info(f"  GPU Name: {torch.cuda.get_device_name(0)}")
    except ImportError:
        logger.warning("  PyTorch not installed. Running in mock simulation mode.")

    mock_training_loop(args.epochs, args.batch_size, args.output_dir)

if __name__ == "__main__":
    main()
