import os
from flask import Flask, jsonify, request
from flask_sqlalchemy import SQLAlchemy
from flask_migrate import Migrate
import random

# App setup
app = Flask(__name__)
basedir = os.path.abspath(os.path.dirname(__file__))
instance_dir = os.path.join(basedir, 'instance')
os.makedirs(instance_dir, exist_ok=True)
db_path = os.path.join(instance_dir, 'heritage.db')
app.config['SQLALCHEMY_DATABASE_URI'] = os.environ.get('DATABASE_URL', 'sqlite:///' + db_path)
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

# Initialize extensions
db = SQLAlchemy(app)
migrate = Migrate(app, db)

# --- Models ---
class Site(db.Model):
    __tablename__ = 'sites'
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    latitude = db.Column(db.Float, nullable=False)
    longitude = db.Column(db.Float, nullable=False)
    description = db.Column(db.Text, nullable=True)
    history = db.Column(db.Text, nullable=True)
    media = db.relationship('Media', backref='site', lazy=True, cascade="all, delete-orphan")

    def to_dict(self):
        return {
            'id': self.id,
            'name': self.name,
            'latitude': self.latitude,
            'longitude': self.longitude,
            'description': self.description,
            'history': self.history,
            'media': [m.to_dict() for m in self.media]
        }

class Media(db.Model):
    __tablename__ = 'media'
    id = db.Column(db.Integer, primary_key=True)
    site_id = db.Column(db.Integer, db.ForeignKey('sites.id'), nullable=False)
    type = db.Column(db.String(20), nullable=False) # 'image' or 'audio'
    url = db.Column(db.String(255), nullable=False)
    caption = db.Column(db.String(255), nullable=True)

    def to_dict(self):
        return {
            'id': self.id,
            'site_id': self.site_id,
            'type': self.type,
            'url': self.url,
            'caption': self.caption
        }

# --- API Routes ---
@app.route('/api/sites', methods=['GET'])
def get_sites():
    """
    Returns a list of all heritage sites.
    Supports location-based querying.
    """
    try:
        lat = request.args.get('lat', type=float)
        lon = request.args.get('lon', type=float)
        radius = request.args.get('radius', type=float, default=5.0) # in kilometers

        query = Site.query

        if lat is not None and lon is not None:
            # This is a simplified distance calculation.
            # For production, a more accurate geospatial query would be better.
            sites = [
                site for site in query.all()
                if haversine(lon, lat, site.longitude, site.latitude) <= radius
            ]
        else:
            sites = query.all()

        return jsonify([site.to_dict() for site in sites])
    except Exception as e:
        return jsonify({'error': 'Failed to fetch sites', 'details': str(e)}), 500

@app.route('/api/sites/<int:site_id>', methods=['GET'])
def get_site(site_id):
    """
    Returns the details for a specific heritage site.
    """
    try:
        site = Site.query.get_or_404(site_id)
        return jsonify(site.to_dict())
    except Exception as e:
        return jsonify({'error': 'Failed to fetch site', 'details': str(e)}), 500

@app.route('/api/recognize', methods=['POST'])
def recognize_image():
    """
    Recognizes an image of a heritage site.
    This is a mock endpoint that simulates real image recognition by returning a random site.
    In production, this would integrate with an image recognition service.
    """
    try:
        if 'image' not in request.files:
            return jsonify({'error': 'No image provided'}), 400

        image = request.files['image']
        
        if image.filename == '':
            return jsonify({'error': 'No image selected'}), 400
        
        # Validate image file type
        allowed_types = ['image/jpeg', 'image/png', 'image/jpg']
        if image.content_type not in allowed_types:
            return jsonify({'error': 'Invalid image format. Please use JPEG or PNG.'}), 400
        
        # Mock image recognition - in production, process the image here
        sites = Site.query.all()
        if not sites:
            return jsonify({'error': 'No sites available in database'}), 404
            
        # Simulate a 70% success rate for more realistic behavior
        if random.random() > 0.7:
            return jsonify({'error': 'No matching heritage site found in image'}), 404
            
        random_site = random.choice(sites)
        return jsonify(random_site.to_dict())
        
    except Exception as e:
        return jsonify({'error': 'Failed to process image', 'details': str(e)}), 500


def haversine(lon1, lat1, lon2, lat2):
    """
    Calculate the great circle distance in kilometers between two points
    on the earth (specified in decimal degrees).
    """
    from math import radians, cos, sin, asin, sqrt
    # convert decimal degrees to radians
    lon1, lat1, lon2, lat2 = map(radians, [lon1, lat1, lon2, lat2])

    # haversine formula
    dlon = lon2 - lon1
    dlat = lat2 - lat1
    a = sin(dlat/2)**2 + cos(lat1) * cos(lat2) * sin(dlon/2)**2
    c = 2 * asin(sqrt(a))
    r = 6371 # Radius of earth in kilometers.
    return c * r

@app.route('/health', methods=['GET'])
def health():
    try:
        # Simple DB check
        db.session.execute(db.text('SELECT 1'))
        return jsonify({'status': 'ok'}), 200
    except Exception as e:
        return jsonify({'status': 'error', 'details': str(e)}), 500

if __name__ == '__main__':
    with app.app_context():
        db.create_all()
    app.run(debug=True)