import logging
import boto3
from datetime import datetime

# Configure logger
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('app.log'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

# S3 client
s3 = boto3.client('s3')

def upload_logs_to_s3(bucket_name, log_file='app.log'):
    try:
        timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
        s3_key = f'logs/{timestamp}_app.log'
        
        s3.upload_file(log_file, bucket_name, s3_key)
        logger.info(f'Logs uploaded to s3://{bucket_name}/{s3_key}')
        return True
    except Exception as e:
        logger.error(f'Failed to upload logs: {e}')
        return False

# Example usage
if __name__ == '__main__':
    logger.info('Application started')
    logger.warning('This is a warning')
    logger.error('This is an error')
    
    upload_logs_to_s3('habibi-321-123')
